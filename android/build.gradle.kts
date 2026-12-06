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

// ✅ 1) حقن flutter extension في كل المشاريع الفرعية قبل التقييم
subprojects {
    if (project.extensions.findByName("flutter") == null) {
        project.extensions.create("flutter", FlutterExtension::class.java)
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

// ✅ 2) ضمان compileSdkVersion + minSdk + targetSdk بعد التقييم
subprojects {
    project.afterEvaluate {
        val androidExt = project.extensions.findByName("android")
        if (androidExt is com.android.build.gradle.BaseExtension) {
            if (androidExt.compileSdkVersion == null) {
                androidExt.compileSdkVersion(35)
            }
            androidExt.defaultConfig?.let { dc ->
                if (dc.minSdkVersion == null) dc.minSdkVersion(21)
                if (dc.targetSdkVersion == null) dc.targetSdkVersion(35)
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// ✅ 3) تعريف FlutterExtension يدوياً (بدل الاعتماد على flutter.gradle)
open class FlutterExtension {
    val compileSdkVersion: Int = 35
    val minSdkVersion: Int = 21
    val targetSdkVersion: Int = 35
    val ndkVersion: String = "26.1.10909125"
}
