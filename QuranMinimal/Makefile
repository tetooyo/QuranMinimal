ARCHS = armv7
TARGET = iphone:clang:latest:9.0

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = QuranMinimal
QuranMinimal_FILES = main.m QuranApp.m
QuranMinimal_FRAMEWORKS = UIKit Foundation CoreGraphics
QuranMinimal_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/application.mk