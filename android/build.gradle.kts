allprojects {
    repositories {
        google()
        mavenCentral()
    }

    // Lint (lintVital*) crashes on JDK 17 inside plugin modules
    // (NoSuchMethodError: List.removeLast). It is a code-check step only and
    // does not affect the APK, so it is skipped for release builds.
    tasks.matching { it.name.startsWith("lintVital") }.configureEach {
        enabled = false
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
