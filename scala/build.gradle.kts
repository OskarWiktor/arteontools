plugins {
    scala
    `java-library`
    `maven-publish`
    signing
}

group = "com.arteontools"
version = "1.0.0"

val scalaBinary = providers.gradleProperty("scalaBinary").getOrElse("3")
val scalaLibrary = when (scalaBinary) {
    "3" -> "org.scala-lang:scala3-library_3:3.3.6"
    "2.13" -> "org.scala-lang:scala-library:2.13.16"
    else -> error("scalaBinary must be 3 or 2.13, not $scalaBinary")
}

// Each Scala version gets its own folder, so both builds can live side by side.
layout.buildDirectory = file("build/$scalaBinary")

repositories { mavenCentral() }

dependencies {
    api(scalaLibrary)
    testImplementation("org.scalameta:munit_$scalaBinary:1.1.1")
}

java { withSourcesJar() }

tasks.withType<ScalaCompile>().configureEach {
    // Scala 3.3 calls the option differently than Scala 2.13.
    val javaRelease = if (scalaBinary == "3") listOf("-java-output-version", "11") else listOf("-release", "11")
    scalaCompileOptions.additionalParameters = javaRelease + "-Xfatal-warnings"
    options.release = 11
}

tasks.test { useJUnit() }

// Scaladoc is published as the documentation archive that Maven Central asks for.
val documentationJar by tasks.registering(Jar::class) {
    archiveClassifier.set("javadoc")
    from(tasks.scaladoc)
}

publishing {
    repositories { maven(file("build/staging")) { name = "staging" } }
    publications.create<MavenPublication>("library") {
        artifactId = "designcalc-scala_$scalaBinary"
        from(components["java"])
        artifact(documentationJar)
        pom {
            name.set("designcalc-scala")
            description.set(
                "WCAG color contrast, print sizes in pixels and rem units for Scala 3 and Scala 2.13. " +
                    "A small library without dependencies.",
            )
            url.set("https://arteontools.com")
            inceptionYear.set("2026")
            licenses {
                license {
                    name.set("MIT License")
                    url.set("https://opensource.org/license/mit")
                }
            }
            organization {
                name.set("ArteonTools")
                url.set("https://arteontools.com")
            }
            developers {
                developer {
                    name.set("ArteonTools")
                    email.set("contact@arteontools.com")
                    organization.set("ArteonTools")
                    organizationUrl.set("https://arteontools.com")
                }
            }
            scm {
                connection.set("scm:git:https://github.com/OskarWiktor/arteontools.git")
                url.set("https://github.com/OskarWiktor/arteontools")
            }
        }
    }
}

signing {
    isRequired = providers.gradleProperty("sign").isPresent
    useGpgCmd()
    if (isRequired) sign(publishing.publications)
}
