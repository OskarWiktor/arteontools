package com.arteontools.colorcontrast;

import java.util.concurrent.Callable;
import org.gradle.api.Plugin;
import org.gradle.api.Project;
import org.gradle.api.file.Directory;
import org.gradle.api.tasks.TaskProvider;
import org.gradle.language.base.plugins.LifecycleBasePlugin;

/** Adds the {@code checkColorContrast} task and runs it as a part of {@code check}. */
public class ColorContrastPlugin implements Plugin<Project> {
    @Override
    public void apply(Project project) {
        project.getPluginManager().apply(LifecycleBasePlugin.class);

        ColorContrastExtension extension =
                project.getExtensions().create("colorContrast", ColorContrastExtension.class);
        extension.getLevel().convention("AA");
        extension.getLargeText().convention(false);
        extension.getFailBuild().convention(true);

        Directory defaultFolder = project.getLayout().getProjectDirectory().dir("src/main/res");
        Callable<Object> resFolders = () ->
                extension.getResFolders().getFrom().isEmpty() ? defaultFolder : extension.getResFolders();

        TaskProvider<CheckColorContrast> check =
                project.getTasks().register("checkColorContrast", CheckColorContrast.class, task -> {
                    task.setGroup(LifecycleBasePlugin.VERIFICATION_GROUP);
                    task.setDescription("Checks the contrast of the text and background colors.");
                    task.getPairs().set(extension.getPairs());
                    task.getResFolders().from(resFolders);
                    task.getLevel().set(extension.getLevel());
                    task.getLargeText().set(extension.getLargeText());
                    task.getFailBuild().set(extension.getFailBuild());
                    task.getReport().set(project.getLayout().getBuildDirectory().file("reports/color-contrast.txt"));
                });
        project.getTasks().named(LifecycleBasePlugin.CHECK_TASK_NAME, task -> task.dependsOn(check));
    }
}
