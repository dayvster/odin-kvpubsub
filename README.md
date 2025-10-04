# Odin PubSub & KVStore Example

This project demonstrates a simple PubSub system and a Key-Value Store implemented in Odin. The `main` program shows how to use both together.

## Structure
- `src/pubsub.odin`: PubSub implementation
- `src/kvstore.odin`: Key-Value Store implementation
- `src/main.odin`: Example usage

## Running
Make sure you have the [Odin compiler](https://odin-lang.org/) installed.

```
odin run src/main.odin
```

You should see output showing a published message and its storage in the kvstore.
