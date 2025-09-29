package internal

import (
	"os"

	"github.com/davecgh/go-spew/spew"
)

func Dd(v ...interface{}) {
	Dump(v...)

	os.Exit(1)
}

func Dump(v ...interface{}) {
	spew.Dump(v...)
}
