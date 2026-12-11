package discord

when ODIN_OS == .Windows {
	foreign import lib "../lib/windows/discord_partner_sdk.lib"
} else when ODIN_OS == .Linux {
	foreign import lib "../lib/linux/libdiscord_partner_sdk.so"
} else when ODIN_OS == .Darwin {
	foreign import lib "../lib/macos/libdiscord_partner_sdk.dylib"
} else {
	#panic("discord: unsupported OS")
}

// Raw 1:1 bindings. Names, argument order, and return types mirror the C API;
// link_prefix supplies the `Discord_` prefix.
@(default_calling_convention = "c", link_prefix = "Discord_")
foreign lib {
	// Pumps the SDK event loop. Call once per frame / tick.
	RunCallbacks :: proc() ---

	// Client lifecycle
	Client_Init             :: proc(self: ^Client) ---
	Client_Drop             :: proc(self: ^Client) ---
	Client_SetApplicationId :: proc(self: ^Client, id: u64) ---

	// Rich Presence. UpdateRichPresence is asynchronous: cb fires on a later
	// RunCallbacks once Discord acknowledges the update.
	Client_UpdateRichPresence :: proc(
		self:     ^Client,
		activity: ^Activity,
		cb:       Update_Rich_Presence_Callback,
		free:     Free_Fn,
		userdata: rawptr,
	) ---
	Client_ClearRichPresence :: proc(self: ^Client) ---

	// Activity lifecycle
	Activity_Init :: proc(self: ^Activity) ---
	Activity_Drop :: proc(self: ^Activity) ---

	// Activity fields
	Activity_SetType    :: proc(self: ^Activity, type: Activity_Types) ---
	Activity_SetState   :: proc(self: ^Activity, state:   ^String) ---
	Activity_SetDetails :: proc(self: ^Activity, details: ^String) ---

	// Result inspection
	ClientResult_Successful :: proc(self: ^Client_Result) -> bool ---
}
