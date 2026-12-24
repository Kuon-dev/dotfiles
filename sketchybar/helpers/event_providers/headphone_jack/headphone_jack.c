// Reports whether something is plugged into the built-in headphone jack.
//
//   headphone_jack               print 1 (plugged in) or 0 and exit
//   headphone_jack <event-name>  trigger the event with plugged=1/0 each time
//                                an audio device appears or disappears
//
// On Apple Silicon the jack is its own built-in output device that only exists
// while something is plugged in, so there is nothing to poll.
#include <CoreAudio/CoreAudio.h>
#include <dispatch/dispatch.h>
#include <stdbool.h>
#include <string.h>
#include "../sketchybar.h"

static const AudioObjectPropertyAddress DEVICES = {
  kAudioHardwarePropertyDevices,
  kAudioObjectPropertyScopeGlobal,
  kAudioObjectPropertyElementMain
};

static bool get_u32(AudioObjectID device, AudioObjectPropertySelector selector,
                    AudioObjectPropertyScope scope, UInt32* value) {
  AudioObjectPropertyAddress address = {
    selector, scope, kAudioObjectPropertyElementMain
  };
  UInt32 size = sizeof(*value);
  return AudioObjectGetPropertyData(device, &address, 0, NULL, &size, value)
         == noErr;
}

static bool is_headphone_jack(AudioObjectID device) {
  UInt32 transport = 0, source = 0;
  return get_u32(device, kAudioDevicePropertyTransportType,
                 kAudioObjectPropertyScopeGlobal, &transport)
         && transport == kAudioDeviceTransportTypeBuiltIn
         && get_u32(device, kAudioDevicePropertyDataSource,
                    kAudioObjectPropertyScopeOutput, &source)
         && source != 'ispk';  // internal speakers
}

static bool headphones_plugged(void) {
  AudioObjectID devices[128];
  UInt32 size = sizeof(devices);
  if (AudioObjectGetPropertyData(kAudioObjectSystemObject, &DEVICES,
                                 0, NULL, &size, devices) != noErr) {
    return false;
  }

  for (UInt32 i = 0; i < size / sizeof(devices[0]); i++) {
    if (is_headphone_jack(devices[i])) return true;
  }
  return false;
}

int main(int argc, char** argv) {
  if (argc < 2) {
    printf("%d\n", headphones_plugged());
    return 0;
  }

  const char* event = argv[1];
  OSStatus status = AudioObjectAddPropertyListenerBlock(
    kAudioObjectSystemObject, &DEVICES, dispatch_get_main_queue(),
    ^(UInt32 count, const AudioObjectPropertyAddress* addresses) {
      char message[512];
      snprintf(message, sizeof(message), "--trigger '%s' plugged='%d'",
               event, headphones_plugged());
      sketchybar(message);
    });
  if (status != noErr) return 1;

  dispatch_main();
}
