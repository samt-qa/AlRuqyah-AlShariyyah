package com.samt.ruqya

import com.ryanheise.audioservice.AudioServiceActivity

// AudioServiceActivity (a FlutterActivity) keeps one Flutter engine shared with the
// background audio service, so recitation continues with the screen off.
class MainActivity : AudioServiceActivity()
