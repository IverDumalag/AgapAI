package com.example.agapai

import android.os.Build
import android.window.OnBackInvokedDispatcher
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
	override fun onResume() {
		super.onResume()
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
			onBackInvokedDispatcher.registerOnBackInvokedCallback(
				OnBackInvokedDispatcher.PRIORITY_DEFAULT
			) {
				// Ask Flutter to pop; if it can't, finish activity.
				val nav = flutterEngine?.navigationChannel
				nav?.popRoute()
			}
		}
	}
}
