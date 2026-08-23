// This example shows how to optionally wrap your normal allocator in a tracking
// allocator when the program is compiled with `-debug` being set.
//
// The tracking allocator will then reflect any still live allocations at the end.

package trackingexample

import "core:fmt"
import "core:mem"

// run with `odin run <path> -debug` to set ODIN_DEBUG
main :: proc() {
	when ODIN_DEBUG {
		fmt.printf("tracking leaky allocations\n")
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				fmt.eprintf("=== %v Allocations leaking! ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					// .location contains both filename and line of where the allocation was made
					fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}

	// BUG, we allocate, but never free the memory!
	v := new(int, context.allocator)
}
