#!/usr/bin/env python3
"""Check whether an application is reachable and returns a successful HTTP status."""

import argparse
import sys
import urllib.error
import urllib.request


def check(url: str, expected_status: int, timeout: int) -> tuple[bool, int | None, str]:
    try:
        request = urllib.request.Request(url, method="GET")
    except ValueError as error:
        return False, None, f"Invalid URL: {error}"

    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            status = response.getcode()
            ok = status == expected_status
            reason = "HTTP status matches expected value" if ok else "Unexpected HTTP status"
            return ok, status, reason
    except urllib.error.HTTPError as error:
        status = error.code
        ok = status == expected_status
        reason = "HTTP error response" if not ok else "HTTP status matches expected value"
        return ok, status, reason
    except urllib.error.URLError as error:
        return False, None, str(error.reason)
    except TimeoutError:
        return False, None, "Request timed out"
    except ValueError as error:
        return False, None, f"Invalid URL: {error}"


def main() -> int:
    parser = argparse.ArgumentParser(description="Application health checker")
    parser.add_argument("url", help="Application URL to check")
    parser.add_argument("--expected-status", type=int, default=200, help="Expected HTTP status code")
    parser.add_argument("--timeout", type=int, default=10, help="Request timeout in seconds")
    args = parser.parse_args()

    print("Application Health Check")
    print(f"Target: {args.url}")

    ok, status, reason = check(args.url, args.expected_status, args.timeout)

    if status is not None:
        print(f"HTTP Status: {status}")
    print(f"Result: {'UP' if ok else 'DOWN'}")
    if not ok:
        print(f"Reason: {reason}")

    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
