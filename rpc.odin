package discord

// Keeps a single global client, which is the common case for Rich Presence.
// If you need multiple clients, use the raw Client_* procs directly instead.

@(private) g_client: Client
@(private) g_ready:  bool

Error :: enum {
	None,
	Not_Initialized,
	Already_Initialized,
}

// init creates the client and sets your Application ID.
// Rich Presence works with no OAuth: the desktop Discord client must be
// running and the application_id must be valid. Returns .Already_Initialized
// if init was already called.
init :: proc(application_id: u64) -> Error {
	if g_ready do return .Already_Initialized
	Client_Init(&g_client)
	Client_SetApplicationId(&g_client, application_id)
	g_ready = true
	return .None
}

// shutdown releases the client. Safe to call multiple times.
shutdown :: proc() {
	if !g_ready do return
	Client_Drop(&g_client)
	g_ready = false
}

// update pumps the SDK. Call once per frame / loop iteration, always from the
// same thread: the SDK delivers callbacks on the thread that calls this.
update :: proc() {
	if g_ready do RunCallbacks()
}

// set_presence pushes a new Rich Presence state.
// details is the first line, state is the second line, as Discord renders them.
set_presence :: proc(
	details:  string,
	state:    string,
	type:     Activity_Types = .Playing,
) -> Error {
	if !g_ready do return .Not_Initialized

	a: Activity
	Activity_Init(&a)
	defer Activity_Drop(&a)

	Activity_SetType(&a, type)
	activity_set_details(&a, details)
	activity_set_state(&a, state)

	Client_UpdateRichPresence(&g_client, &a, nil, nil, nil)
	return .None
}

// clear_presence removes the Rich Presence.
clear_presence :: proc() -> Error {
	if !g_ready do return .Not_Initialized
	Client_ClearRichPresence(&g_client)
	return .None
}
