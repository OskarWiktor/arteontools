package com.arteontools.colorcontrast;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import org.gradle.testkit.runner.BuildResult;
import org.gradle.testkit.runner.GradleRunner;
import org.gradle.testkit.runner.TaskOutcome;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

/** Runs the plugin in real builds. */
class ColorContrastPluginTest {
    @TempDir
    Path project;

    @BeforeEach
    void setUp() throws IOException {
        write("settings.gradle.kts", "rootProject.name = \"app\"");
        write("src/main/res/values/colors.xml", "<resources>"
                + "<color name=\"white\">#FFF</color>"
                + "<color name=\"brand\">#1A73E8</color>"
                + "<color name=\"text\">#767676</color>"
                + "<color name=\"text_alias\">@color/text</color>"
                + "<color name=\"faded\">#80000000</color>"
                + "<color name=\"system\">@android:color/black</color>"
                + "<color name=\"loop_a\">@color/loop_b</color>"
                + "<color name=\"loop_b\">@color/loop_a</color>"
                + "<item name=\"surface\" type=\"color\">#FFFFFF</item>"
                + "<string name=\"title\">#000000</string>"
                + "</resources>");
    }

    @Test
    void passesAndWritesTheReport() throws IOException {
        build("pair(\"text\", \"surface\", \"white\")\n pair(\"brand\", \"white\")");
        BuildResult result = runner("check").build();
        assertEquals(TaskOutcome.SUCCESS, result.task(":checkColorContrast").getOutcome());
        assertEquals("pass   4.54:1  text on surface (light)\npass   4.54:1  text on white (light)\n"
                + "pass   4.50:1  brand on white (light)\n", report());
    }

    @Test
    void failsAndNamesThePair() throws IOException {
        build("pair(\"#777777\", \"white\")");
        BuildResult result = runner("check").buildAndFail();
        assertTrue(result.getOutput().contains("Color pairs below 4.5:1: 1 of 1"), result.getOutput());
        assertEquals("FAIL   4.47:1  #777777 on white (light)\n", report());
    }

    @Test
    void onlyWarnsWhenTheBuildShouldNotFail() throws IOException {
        build("failBuild.set(false)\n pair(\"#777777\", \"white\")");
        assertTrue(run().getOutput().contains("FAIL   4.47:1"));
    }

    @Test
    void usesTheChosenLevel() throws IOException {
        build("level.set(\"aaa\")\n pair(\"text\", \"white\")");
        assertTrue(fail().contains("below 7.0:1"));
        build("level.set(\"AAA\")\n largeText.set(true)\n pair(\"text\", \"white\")");
        assertTrue(run().getOutput().contains("at least 4.5:1"));
        build("largeText.set(true)\n pair(\"#949494\", \"white\")");
        assertTrue(run().getOutput().contains("at least 3.0:1"));
        build("level.set(\"B\")\n pair(\"text\", \"white\")");
        assertTrue(fail().contains("Use \"AA\" or \"AAA\""));
    }

    @Test
    void checksTheDarkThemeThroughReferences() throws IOException {
        write("src/main/res/values-night/colors.xml",
                "<resources><color name=\"text\">#333333</color><color name=\"surface\">#121212</color></resources>");
        build("pair(\"text_alias\", \"surface\")\n pair(\"brand\", \"white\")");
        fail();
        assertEquals("pass   4.54:1  text_alias on surface (light)\nFAIL   1.48:1  text_alias on surface (dark)\n"
                + "pass   4.50:1  brand on white (light)\n", report());
    }

    @Test
    void drawsTranslucentTextOverTheBackground() throws IOException {
        build("pair(\"faded\", \"white\")\n pair(\"system\", \"white\")");
        fail();
        assertEquals("FAIL   4.00:1  faded on white (light)\npass  21.00:1  system on white (light)\n", report());
    }

    @Test
    void explainsColorsItCannotMeasure() throws IOException {
        build("pair(\"text\", \"faded\")");
        assertTrue(fail().contains("\"faded\" is translucent"));
        build("pair(\"loop_a\", \"white\")");
        assertTrue(fail().contains("\"loop_a\" has no value that can be measured in the light theme"));
        build("pair(\"title\", \"white\")");
        assertTrue(fail().contains("no color named \"title\""));
        build("pair(\"#80FFFFFF\", \"white\")");
        assertTrue(fail().contains("no color named \"#80FFFFFF\""));
        build("pair(\"\", \"white\")");
        assertTrue(fail().contains("no color named \"\""));
    }

    @Test
    void namesTheBrokenFile() throws IOException {
        write("src/main/res/values/broken.xml", "<resources><color name=\"x\">#000</resources>");
        build("pair(\"text\", \"white\")");
        assertTrue(fail().contains("broken.xml"));
    }

    @Test
    void doesNotReadExternalEntities() throws IOException {
        write("secret.txt", "#000000");
        write("src/main/res/values/entity.xml", "<!DOCTYPE resources [<!ENTITY e SYSTEM \""
                + project.resolve("secret.txt").toUri() + "\">]><resources><color name=\"leak\">&e;</color></resources>");
        build("pair(\"leak\", \"white\")");
        assertTrue(fail().contains("\"leak\" has no value"));
    }

    @Test
    void readsOtherResFolders() throws IOException {
        write("src/pro/res/values/colors.xml", "<resources><color name=\"text\">#000000</color></resources>");
        build("resFolders.from(\"src/main/res\", \"src/pro/res\")\n pair(\"text\", \"white\")");
        run();
        assertEquals("pass  21.00:1  text on white (light)\n", report());
    }

    @Test
    void worksWithoutPairsAndWithoutAResFolder() throws IOException {
        build("");
        assertTrue(run().getOutput().contains("No color pairs to check"));
        build("resFolders.from(\"missing\")\n pair(\"#000\", \"#FFFFFF\")");
        assertTrue(run().getOutput().contains("21.00:1  #000 on #FFFFFF"));
    }

    @Test
    void worksInAGroovyBuildScript() throws IOException {
        write("build.gradle", "plugins { id 'com.arteontools.color-contrast' }\n"
                + "colorContrast {\n level = 'AA'\n pair 'text', 'white'\n pairs.put('brand', ['white', 'surface'])\n}");
        run();
        assertEquals(3, report().lines().count());
    }

    @Test
    void reusesItsResultAndTheConfigurationCache() throws IOException {
        build("pair(\"text\", \"white\")");
        runner("checkColorContrast", "--configuration-cache").build();
        BuildResult second = runner("checkColorContrast", "--configuration-cache").build();
        assertEquals(TaskOutcome.UP_TO_DATE, second.task(":checkColorContrast").getOutcome());
        assertTrue(second.getOutput().contains("Reusing configuration cache"), second.getOutput());

        write("src/main/res/values/colors.xml",
                "<resources><color name=\"white\">#FFF</color><color name=\"text\">#AAA</color></resources>");
        BuildResult third = runner("checkColorContrast", "--configuration-cache").buildAndFail();
        assertTrue(third.getOutput().contains("FAIL   2.32:1"), third.getOutput());
    }

    private void build(String colorContrast) throws IOException {
        write("build.gradle.kts", "plugins { id(\"com.arteontools.color-contrast\") }\ncolorContrast {\n"
                + colorContrast + "\n}\n");
    }

    private BuildResult run() {
        BuildResult result = runner("checkColorContrast").build();
        assertFalse(result.getOutput().contains("Exception"), result.getOutput());
        return result;
    }

    private String fail() {
        return runner("checkColorContrast").buildAndFail().getOutput();
    }

    private GradleRunner runner(String... arguments) {
        List<String> all = new ArrayList<>(List.of(arguments));
        all.add("--warning-mode=fail");
        GradleRunner runner = GradleRunner.create()
                .withProjectDir(project.toFile())
                .withPluginClasspath()
                .withArguments(all);
        String version = System.getProperty("testGradleVersion", "");
        return version.isEmpty() ? runner : runner.withGradleVersion(version);
    }

    private String report() throws IOException {
        return Files.readString(new File(project.toFile(), "build/reports/color-contrast.txt").toPath());
    }

    private void write(String name, String content) throws IOException {
        Path file = project.resolve(name);
        Files.createDirectories(file.getParent());
        Files.writeString(file, content);
    }
}
