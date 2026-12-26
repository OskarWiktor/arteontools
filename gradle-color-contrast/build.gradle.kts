import org.gradle.plugin.compatibility.compatibility

plugins {
    `java-gradle-plugin`
    id("com.gradle.plugin-publish") version "2.2.1"
}

group = "com.arteontools"
version = "1.0.0"

repositories {
    mavenCentral()
}

dependencies {
    testImplementation(platform("org.junit:junit-bom:5.13.4"))
    testImplementation("org.junit.jupiter:junit-jupiter")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.withType<JavaCompile>().configureEach {
    options.release = 11
    options.encoding = "UTF-8"
}

tasks.test {
    useJUnitPlatform()
    // Runs the functional tests on another Gradle: -PtestGradleVersion=7.6.6
    systemProperty("testGradleVersion", providers.gradleProperty("testGradleVersion").getOrElse(""))
}

gradlePlugin {
    website = "https://arteontools.com/embed/docs/gradle-color-contrast/index.html"
    vcsUrl = "https://github.com/OskarWiktor/arteontools"
    plugins {
        create("colorContrast") {
            id = "com.arteontools.color-contrast"
            implementationClass = "com.arteontools.colorcontrast.ColorContrastPlugin"
            displayName = "Color contrast check"
            description = "Checks the WCAG 2 contrast of the text and background colors in an Android res folder, in the light and the dark theme, and fails the build when a pair is too hard to read."
            tags = listOf("android", "accessibility", "a11y", "wcag", "color", "contrast")
            compatibility {
                features {
                    configurationCache = true
                }
            }
        }
    }
}
