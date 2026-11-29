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
    afterEvaluate {
        val android = extensions.findByName("android") ?: return@afterEvaluate
        val getSdk = android.javaClass.methods.firstOrNull {
            it.name == "getCompileSdk" && it.parameterCount == 0
        } ?: return@afterEvaluate
        val setSdk = android.javaClass.methods.firstOrNull {
            it.name == "setCompileSdk" && it.parameterCount == 1
        } ?: return@afterEvaluate
        val current = getSdk.invoke(android) as? Int ?: return@afterEvaluate
        if (current < 36) {
            setSdk.invoke(android, 36)
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
