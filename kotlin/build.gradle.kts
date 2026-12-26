plugins {
    kotlin("multiplatform") version "2.4.21"
    `maven-publish`
    signing
}

group = "com.arteontools"
version = "1.0.0"

repositories { mavenCentral() }

kotlin {
    explicitApi()
    compilerOptions { allWarningsAsErrors.set(true) }

    jvm { compilerOptions { jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11) } }
    js { nodejs() }
    wasmJs { nodejs() }
    linuxX64()

    sourceSets { commonTest.dependencies { implementation(kotlin("test")) } }
}

// Maven Central asks for a documentation archive with every publication.
val documentationJar by tasks.registering(Jar::class) {
    archiveClassifier.set("javadoc")
    from("README.md")
}

publishing {
    repositories { maven(layout.buildDirectory.dir("staging")) { name = "staging" } }
    publications.withType<MavenPublication>().configureEach {
        artifact(documentationJar)
        pom {
            name.set("designcalc-kotlin")
            description.set(
                "WCAG color contrast, print sizes in pixels and rem units for Kotlin Multiplatform. " +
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

// Every publication shares the documentation archive, so each upload waits for all signatures.
tasks.withType<PublishToMavenRepository>().configureEach { mustRunAfter(tasks.withType<Sign>()) }
