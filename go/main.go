package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main() {
	scanner := bufio.NewScanner(os.Stdin)

	for scanner.Scan() {
		userInput := strings.TrimSpace(scanner.Text())

		switch userInput {
		case "你有没有驾照？":
			fmt.Println("有")
		case "有就请出示驾照":
			fmt.Println("算了嘛警官")
		default:
			return
		}
	}
}