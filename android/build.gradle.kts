allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// ✅ 1) توفير flutter extension للمشاريع الفرعية (Groovy plugins تتوقعه)
subprojects {
    if (project.extensions.findByName("flutter") == null) {
        project.extensions.create("flutter", object {
            val compileSdkVersion = 35
            val minSdkVersion = 21
            val targetSdkVersion = 35
            val ndkVersion = "26.1.10909125"
        })
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

// ✅ 2) ضمان compileSdkVersion بعد التقييم (احتياطي)
subprojects {
    project.afterEvaluate {
        val androidExt = project.extensions.findByName("android")
        if (androidExt is com.android.build.gradle.BaseExtension) {
            if (androidExt.compileSdkVersion == null) {
                androidExt.compileSdkVersion(35)
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
