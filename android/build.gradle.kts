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

// ปลั๊กอินบางตัว (เช่น flutter_ringtone_player) ล็อก compileSdk เก่า ทำให้ build ไม่ผ่าน
// จึงบังคับให้เท่ากับของแอป ต้องอยู่ก่อน evaluationDependsOn(":app") ด้านล่าง
subprojects {
    afterEvaluate {
        extensions.findByType(com.android.build.api.dsl.LibraryExtension::class.java)?.let { lib ->
            val current = lib.compileSdk ?: 0
            if (current < 36) {
                lib.compileSdk = 36
            }
        }
    }
}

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
