package main

import (
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"

	bert "github.com/go-skynet/go-bert.cpp"
)

var (
	threads = 4
	tokens  = 128
)

type service struct {
	*http.Server
	bert *bert.Bert
}

func (s *service) createEmbedding(w http.ResponseWriter, r *http.Request) {
	text, err := io.ReadAll(r.Body)
	if err != nil {
		http.Error(w, "failed to read body",
			http.StatusBadRequest)

		return
	}

	res, err := s.bert.Embeddings(string(text), bert.SetThreads(threads))
	if err != nil {
		http.Error(w, fmt.Sprintf("failed to create embedding: %v", err),
			http.StatusInternalServerError)

		return
	}

	w.Header().Add("Content-Type", "application/json")
	w.WriteHeader(http.StatusCreated)

	json.NewEncoder(w).Encode(res)
}

func NewService(model *bert.Bert) *service {
	result := &service{
		bert: model,
	}

	mux := http.NewServeMux()
	mux.HandleFunc("/v1/embedding", result.createEmbedding)

	result.Server = &http.Server{
		Addr:    "0.0.0.0:9999",
		Handler: mux,
	}

	return result
}

func main() {
	var model string

	flags := flag.NewFlagSet(os.Args[0], flag.ExitOnError)
	flags.StringVar(
		&model,
		"m",
		"./models/7B/ggml-model-q4_0.bin",
		"path to q4_0.bin model file to load",
	)
	flags.IntVar(&threads, "t", 7, "number of threads to use during computation")

	err := flags.Parse(os.Args[1:])
	if err != nil {
		fmt.Printf("Parsing program arguments failed: %s", err)
		os.Exit(1)
	}
	l, err := bert.New(model)
	if err != nil {
		fmt.Println("Loading the model failed:", err.Error())
		os.Exit(1)
	}
	fmt.Printf("Model loaded successfully.\n")

	server := NewService(l)
	fmt.Println("Listening on", server.Addr)

	if err := server.ListenAndServe(); err != nil {
		if errors.Is(err, http.ErrServerClosed) {
			log.Println("server closed")
		} else {
			log.Fatalf("error listening for server: %v", err)
		}
	}
}
