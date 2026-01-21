#!/usr/bin/env python3
"""
Generate a secure random Flask secret key for production use.

Usage:
    python generate-secret-key.py

This will output a cryptographically secure random key suitable for
use as FLASK_SECRET in your .env file.
"""

import secrets

if __name__ == '__main__':
    secret_key = secrets.token_hex(32)
    print("=" * 70)
    print("FLASK SECRET KEY GENERATOR")
    print("=" * 70)
    print()
    print("Your new secure secret key:")
    print()
    print(secret_key)
    print()
    print("=" * 70)
    print()
    print("Add this to your .env file:")
    print(f"FLASK_SECRET={secret_key}")
    print()
    print("IMPORTANT: Keep this key secret and never commit it to version control!")
    print("=" * 70)
