package main

import "core:fmt"
import "core:mem"
import "core:sync"
import "core:thread"
import "core:time"

// Struct to pass handler and message to threads
ThreadArgs :: struct {
	handler: proc(msg: string),
	msg:     string,
}

KVStore :: struct {
	store: map[string]string,
	mutex: sync.Mutex,
}

kvstore_init :: proc() -> KVStore {
	return KVStore{store = make(map[string]string), mutex = sync.Mutex{}}
}

kv_put :: proc(kv: ^KVStore, key: string, value: string) {
	sync.mutex_lock(&kv.mutex)
	defer sync.mutex_unlock(&kv.mutex)
	kv.store[key] = value
}

kv_get :: proc(kv: ^KVStore, key: string) -> string {
	sync.mutex_lock(&kv.mutex)
	defer sync.mutex_unlock(&kv.mutex)
	if value, ok := kv.store[key]; ok {
		return value
	}
	return ""
}

kvstore_deinit :: proc(kv: ^KVStore) {
	delete(kv.store)
}

PubSub :: struct {
	subscribers: map[string][]proc(msg: string),
}

pubsub_init :: proc() -> PubSub {
	return PubSub{subscribers = make(map[string][]proc(msg: string))}
}

subscribe :: proc(ps: ^PubSub, topic: string, handler: proc(msg: string)) {
	if arr, ok := ps.subscribers[topic]; ok {
		new_arr := make([]proc(msg: string), len(arr) + 1)
		for i in 0 ..< len(arr) {
			new_arr[i] = arr[i]
		}
		new_arr[len(arr)] = handler
		ps.subscribers[topic] = new_arr
	} else {
		ps.subscribers[topic] = []proc(msg: string){handler}
	}
}

publish :: proc(ps: ^PubSub, topic: string, msg: string) {
	if handlers, ok := ps.subscribers[topic]; ok {
		threads := make([dynamic]^thread.Thread, 0, len(handlers))
		defer delete(threads)

		// Allocate ThreadArgs for each handler
		thread_args := make([dynamic]^ThreadArgs, 0, len(handlers))
		defer {
			for args in thread_args {
				free(args)
			}
			delete(thread_args)
		}

		for handler in handlers {
			msg_ptr := new(string)
			msg_ptr^ = msg
			t := thread.create(proc(t: ^thread.Thread) {
				handler := cast(proc(msg: string))t.user_args[0]
				msg_ptr := cast(^string)t.user_args[1]
				handler(msg_ptr^)
				free(msg_ptr)
			})
			t.user_args[0] = rawptr(handler)
			t.user_args[1] = rawptr(msg_ptr)
			thread.start(t)
			append(&threads, t)
		}

		for t in threads {
			thread.join(t)
			thread.destroy(t)
		}
	}
}

pubsub_deinit :: proc(ps: ^PubSub) {
	for topic, handlers in ps.subscribers {
		delete(handlers)
	}
	delete(ps.subscribers)
}

kv: KVStore

main :: proc() {
	kv = kvstore_init()
	ps := pubsub_init()

	handler1 :: proc(msg: string) {
		fmt.println("Sub1 got:", msg)
		kv_put(&kv, "last_msg", msg)
	}

	handler2 :: proc(msg: string) {
		fmt.println("Sub2 got:", msg)
	}

	handler3 :: proc(msg: string) {
		fmt.println("Sub3 got:", msg)
	}

	subscribe(&ps, "demo", handler1)
	subscribe(&ps, "demo", handler2)
	subscribe(&ps, "demo", handler3)

	publish(&ps, "demo", "Welcome to dayvster.com")

	time.sleep(2 * time.Second)
	publish(&ps, "demo", "Here's another message after 2 seconds")

	last := kv_get(&kv, "last_msg")
	fmt.println("Last in kvstore:", last)

	pubsub_deinit(&ps)
	kvstore_deinit(&kv)
}

