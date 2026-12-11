package discord

import "core:c"

// Mirrors Discord_String from cdiscord.h: a pointer + length pair, not a C string.
String :: struct {
	ptr:  [^]u8,
	size: c.size_t,
}

// Opaque handles. Each mirrors the SDK's `struct { void *opaque; }`; the SDK owns
// the underlying state. Call the matching *_Init before use and *_Drop to release.
Client        :: struct { _opaque: rawptr }
Activity      :: struct { _opaque: rawptr }
Client_Result :: struct { _opaque: rawptr }

// Values mirror Discord_ActivityTypes in cdiscord.h.
Activity_Types :: enum c.int {
	Playing   = 0,
	Streaming = 1,
	Listening = 2,
	Watching  = 3,
	Custom    = 4,
	Competing = 5,
	Hang      = 6,
}

// Fires on the thread pumping RunCallbacks once a presence update completes.
// userdata is the pointer you passed to Client_UpdateRichPresence.
Update_Rich_Presence_Callback :: #type proc "c" (result: ^Client_Result, userdata: rawptr)

// Called by the SDK to release userdata handed to a callback. Pass nil if you own nothing.
Free_Fn :: #type proc "c" (userdata: rawptr)
