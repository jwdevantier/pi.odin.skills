package cliexample

import "core:fmt"
import "core:os"

main :: proc() {
	arguments := os.args[1:]
	fmt.printf("%v\n", arguments)

	if len(arguments) != 2 {
		fmt.printf("Usage: %v <pattern> <file>\n", os.args[0])
		os.exit(1)
	}

	pattern := arguments[0]
	fname := arguments[1]

}
