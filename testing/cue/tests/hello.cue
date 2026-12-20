package main

#Greeting: {
	name:    string & =~"^[A-Z]"
	message: "Hello, \(name)!"
}

greetings: [...#Greeting]
greetings: [
	{name: "Nix"},
	{name: "Bazel"},
	{name: "CUE"},
]
