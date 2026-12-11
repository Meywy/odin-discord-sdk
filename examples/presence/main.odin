package main

import "core:fmt"
import "core:time"
import discord "../../src"

APPLICATION_ID :: 1431746083104493732 // replace with your own from the Developer Portal

main :: proc() {
	if err := discord.init(APPLICATION_ID); err != .None {
		fmt.eprintfln("discord.init failed: %v", err)
		return
	}
	defer discord.shutdown()

	if err := discord.set_presence("In the main menu", "Looking for a match"); err != .None {
		fmt.eprintfln("set_presence failed: %v", err)
		return
	}

	fmt.println("Presence set. Check your Discord profile. Running for 60s...")

	// Pump the SDK ~60 times per second so the update round-trips.
	for _ in 0 ..< 60 * 60 {
		discord.update()
		time.sleep(16 * time.Millisecond)
	}
}
