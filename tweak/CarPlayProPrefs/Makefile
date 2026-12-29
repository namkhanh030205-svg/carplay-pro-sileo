TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = CarPlayProPrefs

CarPlayProPrefs_FILES = CPRootListController.m
CarPlayProPrefs_FRAMEWORKS = UIKit Foundation
CarPlayProPrefs_PRIVATE_FRAMEWORKS = Preferences
CarPlayProPrefs_INSTALL_PATH = /Library/PreferenceBundles
CarPlayProPrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences$(ECHO_END)
	$(ECHO_NOTHING)cp entry.plist $(THEOS_STAGING_DIR)/Library/PreferenceLoader/Preferences/CarPlayProPrefs.plist$(ECHO_END)
