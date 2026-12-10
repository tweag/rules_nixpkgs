package main

#Greeting: {
	name:    string & !=""
	message: "Hello, \(name)!"
}

greeting: #Greeting & {name: "world"}
