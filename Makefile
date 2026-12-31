TARGET := iphone:clang:latest:14.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = RedirectAppSupport

RedirectAppSupport_FILES = Tweak.x $(THEOS)/vendor/orion/fishhook/fishhook.c
RedirectAppSupport_CFLAGS = -fobjc-arc -I$(THEOS)/vendor/orion/fishhook

include $(THEOS_MAKE_PATH)/tweak.mk
