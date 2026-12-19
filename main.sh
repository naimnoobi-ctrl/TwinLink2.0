#!/usr/bin/env bash
set -euo pipefail

# TwinLink project generator.
# Creates two independent Android demo apps. No call/SMS data is accessed.
cat > settings.gradle.kts <<'EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "TwinLink"
include(":app-a", ":app-b")
EOF

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx3g -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

create_app() {
    local module="$1"
    local app_id="$2"
    local app_label="$3"
    local role="$4"
    local package_path="${app_id//.//}"

    mkdir -p "$module/src/main/java/$package_path"

    cat > "$module/build.gradle.kts" <<EOF
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "$app_id"
    compileSdk = 35
    defaultConfig {
        applicationId = "$app_id"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
}
EOF

    cat > "$module/src/main/AndroidManifest.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <application
        android:allowBackup="false"
        android:label="$app_label"
        android:theme="@android:style/Theme.Material.Light.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

    cat > "$module/src/main/java/$package_path/MainActivity.kt" <<EOF
package $app_id

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val page = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(28, 42, 28, 28)
            setBackgroundColor(Color.rgb(10, 15, 28))
        }

        fun addLine(value: String, size: Float, color: Int = Color.WHITE) {
            page.addView(TextView(this).apply {
                text = value
                textSize = size
                setTextColor(color)
                setPadding(0, 12, 0, 12)
            })
        }

        addLine("TwinLink", 32f)
        addLine("$role", 13f, Color.rgb(80, 210, 190))
        addLine("Device connection demo", 20f)

        val status = TextView(this).apply {
            text = "● Not connected"
            textSize = 16f
            setTextColor(Color.YELLOW)
            setPadding(0, 18, 0, 18)
        }
        page.addView(status)

        page.addView(Button(this).apply {
            text = "START PAIRING DEMO"
            setOnClickListener {
                status.text = "● Pairing service not configured"
            }
        })

        addLine("CALL ACTIVITY", 18f)
        addLine("No call records synced", 14f)
        addLine("SMS MESSAGES", 18f)
        addLine("No messages synced", 14f)
        addLine("REMOTE CALLING", 18f)
        addLine("Internet calling service not configured", 14f)
        addLine("PRIVACY", 18f)
        addLine("This demo does not read, record, or transmit calls or SMS.", 14f)

        setContentView(ScrollView(this).apply { addView(page) })
    }
}
EOF
}

create_app "app-a" "com.twinlink.a" "TwinLink A" "MAIN DEVICE"
create_app "app-b" "com.twinlink.b" "TwinLink B" "COMPANION DEVICE"

echo "TwinLink Android demo project generated."
