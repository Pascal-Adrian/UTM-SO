import os
import random
import signal
import string
import sys


def handle_sigusr1(signum, frame):
    print("SIGUSR1 received!")


def handle_sigusr2(signum, frame):
    print("SIGUSR2 received! Generating random ASCII characters:")
    random_chars = ''.join(random.choices(string.ascii_letters + string.digits, k=100))
    print(random_chars)
    sys.exit(0)


def main():
    signal.signal(signal.SIGUSR1, handle_sigusr1)
    signal.signal(signal.SIGUSR2, handle_sigusr2)

    print(f"Process ID: {os.getpid()}")
    print("Waiting for signals...")

    while True:
        signal.pause()

if __name__ == "__main__":
    main()
