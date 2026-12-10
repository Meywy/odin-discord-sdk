package discord

// Thin Odin-friendly helpers over the raw Activity_* bindings.
// These exist so callers never touch the String struct by hand.

// Builds the SDK's {ptr,size} view over s.
// It does NOT copy: the backing bytes must stay valid for the duration of the SDK call.
string_view :: proc(s: string) -> String {
	return String{ptr = raw_data(s), size = len(s)}
}

// Sets the activity's second line (the "state").
activity_set_state :: proc(a: ^Activity, state: string) {
	v := string_view(state)
	Activity_SetState(a, &v)
}

// Sets the activity's first line (the "details").
activity_set_details :: proc(a: ^Activity, details: string) {
	v := string_view(details)
	Activity_SetDetails(a, &v)
}
