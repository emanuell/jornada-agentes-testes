package main

import (
	"log"
	"net/http"
	"os"

	"usuario-crud-go/internal/users"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	repository := users.NewMemoryRepository()
	server := users.NewServer(repository)

	log.Printf("usuario-crud-go listening on :%s", port)
	if err := http.ListenAndServe(":"+port, server); err != nil {
		log.Fatal(err)
	}
}
