TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = CarPlayPro

CarPlayPro_FILES = main.m AppDelegate.m MainTabBarController.m
CarPlayPro_FRAMEWORKS = UIKit Foundation CoreGraphics AVFoundation
CarPlayPro_CFLAGS = -fobjc-arc -Wall -Wno-deprecated-declarations
CarPlayPro_CODESIGN_FLAGS = -Sentitlements.plist
CarPlayPro_INSTALL_PATH = /Applications

include $(THEOS_MAKE_PATH)/application.mk
