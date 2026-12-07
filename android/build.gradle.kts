allprojects {
    repositories {
        google()
        mavenCentral()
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

// Some plugins (e.g. file_picker 8.x) still declare compileSdk 34, but newer
// AndroidX deps they pull in require 36. Override *after* each plugin has
// applied its own android {} block, otherwise its value wins.
fun Project.forceCompileSdk36() {
    extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)?.compileSdk = 36
}
subprojects {
    if (state.executed) forceCompileSdk36() else afterEvaluate { forceCompileSdk36() }
}

