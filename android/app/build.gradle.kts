plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Só liga o Firebase se o arquivo existir. Sem ele, o app compila e roda, mas sem
// avisos. É o caso de quem baixar o projeto e da esteira da etapa 12.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// A CHAVE que assina o APK. O Android só deixa um APK atualizar o app instalado se os
// dois tiverem a mesma assinatura: é o que impede outra pessoa de publicar uma
// "atualização" falsa. Perdeu a chave? Nunca mais atualiza quem já instalou.
//
// Ela fica fora do projeto. Estas variáveis dizem onde está e qual é a senha:
//   APP_CHAVE_ARQUIVO   C:\Users\voce\.chaves\carteira-app.jks
//   APP_CHAVE_SENHA     a senha que você escolheu ao criar
// takeIf = "só se". Na esteira, segredo que não existe chega como texto vazio.
val chaveArquivo = System.getenv("APP_CHAVE_ARQUIVO")?.takeIf { it.isNotBlank() }

android {
    namespace = "io.github.gabrielmartins7.carteira_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.gabrielmartins7.carteira_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (chaveArquivo != null) {
            create("propria") {
                storeFile = file(chaveArquivo)
                storePassword = System.getenv("APP_CHAVE_SENHA")
                keyAlias = "carteira"
                keyPassword = System.getenv("APP_CHAVE_SENHA")
            }
        }
    }

    buildTypes {
        release {
            // Sem a chave, usa a de testes, que cada computador cria para si. O APK
            // funciona, mas não atualiza um que foi gerado em outra máquina.
            signingConfig = signingConfigs.getByName(if (chaveArquivo != null) "propria" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
