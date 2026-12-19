export THEOS_PACKAGE_SCHEME = roothide
export TARGET = iphone:clang:16.5:15.0
export ARCHS = arm64 arm64e

INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = CCMonoToggle
CCMonoToggle_FILES = CCMonoToggle.m
CCMonoToggle_CFLAGS = -fobjc-arc
CCMonoToggle_FRAMEWORKS = UIKit
CCMonoToggle_PRIVATE_FRAMEWORKS = ControlCenterUIKit
CCMonoToggle_LIBRARIES = Accessibility
CCMonoToggle_INSTALL_PATH = /Library/ControlCenter/Bundles

include $(THEOS_MAKE_PATH)/bundle.mk
