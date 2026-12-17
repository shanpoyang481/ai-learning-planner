from __future__ import annotations

import threading
import time
from collections import deque


class RateLimiter:
    def __init__(
        self,
        limit_per_min: int,
        window_seconds: float = 60.0,
        max_clients: int = 10000,
    ) -> None:
        self.limit_per_min = limit_per_min
        self.window_seconds = window_seconds
        self.max_clients = max(1, max_clients)
        self._lock = threading.Lock()
        self._events: dict[str, deque[float]] = {}

    def is_limited(self, client_key: str) -> bool:
        if self.limit_per_min <= 0:
            return False
        now = time.monotonic()
        with self._lock:
            if client_key not in self._events:
                if len(self._events) >= self.max_clients:
                    oldest = next(iter(self._events))
                    del self._events[oldest]
                self._events[client_key] = deque()
            events = self._events[client_key]
            while events and now - events[0] > self.window_seconds:
                events.popleft()
            if len(events) >= self.limit_per_min:
                return True
            events.append(now)
            return False

    def client_count(self) -> int:
        with self._lock:
            return len(self._events)

    def reset(self) -> None:
        with self._lock:
            self._events.clear()
