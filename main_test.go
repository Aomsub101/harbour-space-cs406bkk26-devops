package main

import "testing"

func TestSimpleFactory(t *testing.T) {
	got := SimpleFactory("Hello", "Aomsub", "From Harbour.Space", "localhost:4444")
	want := Simple{
		Name:        "Hello",
		Description: "Aomsub",
		University:  "From Harbour.Space",
		Url:         "localhost:4444",
	}

	if got != want {
		t.Errorf("got %+v, want %+v", got, want)
	}
}