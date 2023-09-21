# Go-Embed

A simple web-service to generate text-embeddings.

## Usage

```console
./build.sh -d

docker run -d --rm -p 9999:9999 go-embed:latest  
```

The `POST` some text to http://localhost:9999/v1/embedding to get the embedding as a JSON array of floats.

>**Note:** To build the service locally, you need to have `cmake` installed. Use `./build.sh -b` to build.

## Todo

- Add more models, and make them configurable (e.g. via path?)
