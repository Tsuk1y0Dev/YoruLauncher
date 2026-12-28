package com.example.yoru

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.LauncherApps
import android.net.Uri
import android.os.Process
import android.os.UserManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
	private val CHANNEL = "launcher/apps"

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)
		val launcherApps = getSystemService(Context.LAUNCHER_APPS_SERVICE) as LauncherApps
		val userManager = getSystemService(Context.USER_SERVICE) as UserManager

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
			when (call.method) {
				"getApps" -> {
					val appsList = mutableListOf<Map<String, Any>>()
					for (profile in userManager.userProfiles) {
						val userSerial = userManager.getSerialNumberForUser(profile)
						val activities = launcherApps.getActivityList(null, profile)
						for (info in activities) {
							appsList.add(
								mapOf(
									"label" to info.label.toString(),
									"packageName" to info.applicationInfo.packageName,
									"className" to info.componentName.className,
									"userSerial" to userSerial,
									"isShelter" to (profile != Process.myUserHandle())
								)
							)
						}
					}
					result.success(appsList)
				}

				"launchApp" -> {
					val pkg = call.argument<String>("packageName")!!
					val className = call.argument<String>("className")!!
					val userSerial = call.argument<Number>("userSerial")!!.toLong()
					val userHandle = userManager.getUserForSerialNumber(userSerial)
					launcherApps.startMainActivity(ComponentName(pkg, className), userHandle, null, null)
					result.success(true)
				}

				"uninstallApp" -> {
					val pkg = call.argument<String>("packageName")
					val className = call.argument<String>("className")
					val userSerial = call.argument<Number>("userSerial")?.toLong()

					if(pkg == null || className == null || userSerial == null) {
						result.error("INVALID_ARGS", "Missing required arguments", null)
						return@setMethodCallHandler
					}

					val userHandle = userManager.getUserForSerialNumber(userSerial)
					if (userHandle == Process.myUserHandle()) {
						val intent = Intent(Intent.ACTION_DELETE).apply {
							data = Uri.parse("package:$pkg")
							addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) 
						}
						startActivity(intent)
					}else {
						launcherApps.startAppDetailsActivity(
							ComponentName(pkg, className),
							userHandle,
							null,
							null
						)
					}
					result.success(true)
				}

				else -> result.notImplemented()
			}
		}
	}
}
