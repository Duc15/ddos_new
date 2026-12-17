import time


class Metrics:
    def __init__(self):
        self.start = time.time()
        self.requests = 0
        self.connections = 0
        self.errors = 0

    def inc_requests(self, n=1):
        self.requests += n

    def inc_connections(self, n=1):
        self.connections += n

    def inc_errors(self, n=1):
        self.errors += n

    def report(self):
        elapsed = time.time() - self.start
        rps = self.requests / elapsed if elapsed > 0 else 0
        return {
            "elapsed_s": round(elapsed, 2),
            "requests": self.requests,
            "connections": self.connections,
            "errors": self.errors,
            "rps": round(rps, 1),
        }