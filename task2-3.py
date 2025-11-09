import multiprocessing
import random
import time


def producer(producer_id, queue, semaphore):
    while True:
        semaphore.acquire()
        for _ in range(3):
            item = random.randint(1, 100)
            queue.put(item)
            print(f"Producer {producer_id} produced: {item}")
            time.sleep(random.uniform(0.5, 1.5))
        semaphore.release()


def consumer(consumer_id, queue, semaphore):
    while True:
        semaphore.acquire()
        for _ in range(5):
            if not queue.empty():
                item = queue.get()
                print(f"Consumer {consumer_id} consumed: {item}")
        semaphore.release()
        time.sleep(random.uniform(0.5, 1.5))


if __name__ == "__main__":
    queue = multiprocessing.Queue()

    semaphore = multiprocessing.Semaphore(1)

    producers = [multiprocessing.Process(target=producer, args=(i, queue, semaphore)) for i in range(3)]
    consumers = [multiprocessing.Process(target=consumer, args=(i, queue, semaphore)) for i in range(2)]

    for p in producers + consumers:
        p.start()

    for p in producers + consumers:
        p.join()
