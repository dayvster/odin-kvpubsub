package main

import sdl "vendor:sdl2"

// struct in Odin


main :: proc() {
	sdl.Init(sdl.INIT_VIDEO)
	defer sdl.Quit()

	window := sdl.CreateWindow(
		"Odin SDL2 Black Window",
		sdl.WINDOWPOS_CENTERED,
		sdl.WINDOWPOS_CENTERED,
		800,
		600,
		sdl.WINDOW_SHOWN,
	)
	defer sdl.DestroyWindow(window)

	renderer := sdl.CreateRenderer(window, -1, sdl.RENDERER_ACCELERATED)
	defer sdl.DestroyRenderer(renderer)

	event: sdl.Event
	running := true
	for running {
		for sdl.PollEvent(&event) {
			if event.type == sdl.EventType.QUIT {
				running = false
			}
		}

		sdl.SetRenderDrawColor(renderer, 0, 0, 0, 255) // Set color to black (R,G,B,A)
		sdl.RenderClear(renderer) // Fill window with the color
		sdl.RenderPresent(renderer) // Update the display
	}
}
