# Reflection — introduction-to-builds

## What did I do?

I set up Go by adding /usr/local/go/bin to my PATH and checked it with
`go version`. Then I wrote main.go, ran `go build main.go` to get the
./main binary, started it, and confirmed it returned the JSON
`{"Name":"Hello","Description":"World",...}` using [curl localhost:4444 /
the App tab]. I created a GitHub repo, committed main.go and pushed it to
main. For the stretch task I cross-compiled the same file with
`GOOS=linux GOARCH=arm64 go build -o main-arm64 main.go` and compared the
two binaries using `file`.

## What was most surprising?

The `file` output surprised me. ./main was dynamically linked, but
main-arm64, built from the exact same source, was statically linked. At
first I thought different architectures just have different default
settings. After working on DEBUG.md I understood the real reason: when you
cross-compile, Go turns cgo off by default because there is no C
cross-compiler available, so the binary doesn't link against libc. The
native build had cgo on, which is why it depends on glibc. This is the
same thing that broke the binary on the Ubuntu 18.04 VM in the debug
scenario, and seeing it in my own build made that scenario much more
concrete. I was also surprised that a tiny program produces a binary of
several megabytes, since Go bundles its runtime inside it.

## What's still unclear?

The linker is still the biggest gap. I understand the result (static versus
dynamic), but not what the linker actually does when it decides which
libraries to include, or what flags like `-s -w` remove from the binary. I
also struggled with installing the sinatra
gem, so I don't yet understand how Ruby
finds its dependencies at runtime compared to Go. Finally, I can follow the
general idea of the Go code from other languages I know, but I can't yet
read it fluently. For example, I'm not sure how `http.HandleFunc` connects
the handler to incoming requests, or what `log.Fatal` does around
`ListenAndServe`.