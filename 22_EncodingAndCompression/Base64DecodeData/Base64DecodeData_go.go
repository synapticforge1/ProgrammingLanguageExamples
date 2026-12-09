package main

import (
	"encoding/base64"
	"fmt"
)

func main() {
	data := "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g="
	decodedData, err := base64.StdEncoding.DecodeString(data)
	if err != nil {
		fmt.Println("error:", err)
		return
	}
	fmt.Println(string(decodedData))
}
