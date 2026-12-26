package com.arteontools.colorcontrast;

import java.util.Arrays;
import java.util.List;
import org.gradle.api.file.ConfigurableFileCollection;
import org.gradle.api.provider.MapProperty;
import org.gradle.api.provider.Property;

/** The {@code colorContrast} block of a build script. */
public abstract class ColorContrastExtension {
    /** Text colors with the backgrounds they appear on. */
    public abstract MapProperty<String, List<String>> getPairs();

    /** Android res folders. A later folder overrides an earlier one. The default is src/main/res. */
    public abstract ConfigurableFileCollection getResFolders();

    /** "AA" (the default) or "AAA". */
    public abstract Property<String> getLevel();

    /** Uses the lower limit for large text. The default is false. */
    public abstract Property<Boolean> getLargeText();

    /** Fails the build when a pair is below the limit. The default is true. */
    public abstract Property<Boolean> getFailBuild();

    /** Adds one text color with one or more backgrounds. */
    public void pair(String text, String... backgrounds) {
        getPairs().put(text, Arrays.asList(backgrounds));
    }
}
