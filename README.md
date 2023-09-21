# Go-Embed

A simple web-service to generate text-embeddings.

## Usage

```console
./build.sh -d

docker run -d --rm -p 9999:9999 go-embed:latest  
```

The `POST` some text to http://localhost:9999/v1/embedding to get the embedding as a JSON array of floats.

## Todo

- Add more models, and make them configurable (e.g. via path?)
