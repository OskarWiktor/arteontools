package com.arteontools.colorcontrast;

import java.io.IOException;
import java.nio.file.Files;
import java.util.List;
import java.util.stream.Collectors;
import org.gradle.api.DefaultTask;
import org.gradle.api.GradleException;
import org.gradle.api.file.ConfigurableFileCollection;
import org.gradle.api.file.RegularFileProperty;
import org.gradle.api.provider.MapProperty;
import org.gradle.api.provider.Property;
import org.gradle.api.tasks.CacheableTask;
import org.gradle.api.tasks.Input;
import org.gradle.api.tasks.InputFiles;
import org.gradle.api.tasks.OutputFile;
import org.gradle.api.tasks.PathSensitive;
import org.gradle.api.tasks.PathSensitivity;
import org.gradle.api.tasks.TaskAction;

/** Measures the contrast of the listed color pairs and writes a text report. */
@CacheableTask
public abstract class CheckColorContrast extends DefaultTask {
    @Input
    public abstract MapProperty<String, List<String>> getPairs();

    @InputFiles
    @PathSensitive(PathSensitivity.RELATIVE)
    public abstract ConfigurableFileCollection getResFolders();

    @Input
    public abstract Property<String> getLevel();

    @Input
    public abstract Property<Boolean> getLargeText();

    @Input
    public abstract Property<Boolean> getFailBuild();

    @OutputFile
    public abstract RegularFileProperty getReport();

    @TaskAction
    void check() throws IOException {
        double limit = ContrastCheck.limit(getLevel().get(), getLargeText().get());
        AndroidColors colors = new AndroidColors(getResFolders().getFiles());
        List<PairResult> results = new ContrastCheck(colors, limit).measure(getPairs().get());

        String report = results.stream().map(result -> result + "\n").collect(Collectors.joining());
        Files.writeString(getReport().get().getAsFile().toPath(), report);
        if (results.isEmpty()) {
            getLogger().warn("No color pairs to check. Add them in the colorContrast block of the build script.");
            return;
        }

        long failures = results.stream().filter(result -> !result.passed).count();
        if (failures == 0) {
            getLogger().lifecycle("{}Every pair has a contrast of at least {}:1.", report, limit);
            return;
        }
        String message = "Color pairs below " + limit + ":1: " + failures + " of " + results.size() + "\n" + report;
        if (getFailBuild().get()) {
            throw new GradleException(message);
        }
        getLogger().warn(message);
    }
}
