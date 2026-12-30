TARGET := iphone:clang:9.3:6.0
ARCHS := armv7 arm64

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = MyiOSCountry

MyiOSCountry_FILES = main.m AppDelegate.m Models.m ApiService.m MICIcons.m MICSmileys.m MICBBCodeToolbar.m ThemeManager.m FeedViewController.m BoardsViewController.m ThreadsViewController.m MessagesViewController.m DialogsViewController.m ChatViewController.m SocialViewController.m ProfileViewController.m EditProfileViewController.m SettingsViewController.m AboutViewController.m
MyiOSCountry_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore
MyiOSCountry_CFLAGS = -fobjc-arc -Wno-deprecated-declarations

include $(THEOS_MAKE_PATH)/application.mk