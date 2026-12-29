# Hỗ trợ build cả Rootless và RootHide:
#   make package                         -> Rootless (THEOS_PACKAGE_SCHEME=rootless)
#   THEOS_PACKAGE_SCHEME=roothide make package -> RootHide
THEOS_PACKAGE_SCHEME ?= rootless

TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard CarPlay
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = CarPlayPro

CarPlayPro_FILES = Tweak.xm SpeedBubbleView.m PreferencesManager.m
CarPlayPro_CFLAGS = -fobjc-arc -Wall -Wno-deprecated-declarations
CarPlayPro_FRAMEWORKS = UIKit Foundation CoreGraphics AVFoundation CoreLocation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += CarPlayProPrefs CarPlayProApp
include $(THEOS_MAKE_PATH)/aggregate.mk
