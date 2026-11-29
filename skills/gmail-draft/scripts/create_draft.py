#!/usr/bin/env python3
"""Create a draft email in Gmail over IMAP.

This script never sends anything: it appends the message to the Gmail drafts folder.

Credentials come from the environment:

    export GMAIL_ADDRESS="you@gmail.com"
    export GMAIL_APP_PASSWORD="..."

Create an app password at https://myaccount.google.com/apppasswords. The account needs
2-step verification and IMAP enabled.
"""

from __future__ import annotations

import argparse
import imaplib
import os
import re
import ssl
import sys
import time
from email.message import EmailMessage
from email.utils import formatdate
from getpass import getpass

IMAP_HOST = "imap.gmail.com"
IMAP_PORT = 993


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Create a draft in Gmail over IMAP. Never sends anything.",
        epilog="Example: create_draft.py --to ana@example.com --subject Hi --body Hello",
    )
    parser.add_argument(
        "--to", action="append", required=True, metavar="ADDRESS",
        help="recipient; repeat the flag for several recipients",
    )
    parser.add_argument(
        "--cc", action="append", default=[], metavar="ADDRESS",
        help="cc recipient; repeatable",
    )
    parser.add_argument(
        "--bcc", action="append", default=[], metavar="ADDRESS",
        help="bcc recipient; repeatable",
    )
    parser.add_argument("--subject", default="", help="subject line")
    parser.add_argument("--body", help="plain-text body")
    parser.add_argument("--body-file", help="read the plain-text body from this file")
    parser.add_argument(
        "--dry-run", action="store_true",
        help="print the message and exit without connecting to Gmail",
    )
    parser.add_argument(
        "--no-auth-prompt", action="store_true",
        help="fail instead of prompting when the credentials are not in the environment",
    )
    return parser.parse_args()


def read_body(args: argparse.Namespace) -> str:
    if args.body is not None and args.body_file is not None:
        sys.exit("error: use --body or --body-file, not both")
    if args.body_file is not None:
        path = os.path.expanduser(args.body_file)
        if not os.path.isfile(path):
            sys.exit(f"error: body file not found: {path}")
        with open(path, encoding="utf-8") as handle:
            return handle.read()
    if args.body is not None:
        return args.body
    sys.exit("error: provide --body or --body-file")


def check_addresses(addresses: list[str], flag: str) -> None:
    for address in addresses:
        if "@" not in address:
            sys.exit(f"error: invalid address for {flag}: {address!r}")


def credentials(prompt: bool) -> tuple[str, str]:
    address = os.environ.get("GMAIL_ADDRESS", "").strip()
    password = os.environ.get("GMAIL_APP_PASSWORD", "").strip()
    if not address and prompt:
        address = input("Gmail address: ").strip()
    if not password and prompt:
        password = getpass("Gmail app password: ").strip()
    if not address or not password:
        sys.exit(
            "error: set GMAIL_ADDRESS and GMAIL_APP_PASSWORD\n"
            "Create an app password at https://myaccount.google.com/apppasswords"
        )
    return address, password


def build_message(args: argparse.Namespace, body: str, sender: str | None) -> EmailMessage:
    message = EmailMessage()
    if sender:
        message["From"] = sender
    message["To"] = ", ".join(args.to)
    if args.cc:
        message["Cc"] = ", ".join(args.cc)
    if args.bcc:
        message["Bcc"] = ", ".join(args.bcc)
    message["Subject"] = args.subject
    message["Date"] = formatdate(localtime=True)
    message.set_content(body)
    return message


def find_drafts_folder(connection: imaplib.IMAP4_SSL) -> str:
    status, entries = connection.list()
    if status != "OK":
        raise RuntimeError("could not list IMAP folders")
    for entry in entries:
        line = entry.decode("utf-8", "replace") if isinstance(entry, bytes) else str(entry)
        if "\\Drafts" not in line:
            continue
        match = re.search(r'"([^"]+)"\s*$', line)
        if match:
            return match.group(1)
    raise RuntimeError("no drafts folder found; check that IMAP is enabled in Gmail settings")


def main() -> int:
    args = parse_args()
    check_addresses(args.to, "--to")
    check_addresses(args.cc, "--cc")
    check_addresses(args.bcc, "--bcc")

    body = read_body(args)
    sender = os.environ.get("GMAIL_ADDRESS", "").strip() or None
    message = build_message(args, body, sender)

    if args.dry_run:
        print(message.as_string())
        return 0

    address, password = credentials(prompt=not args.no_auth_prompt)
    if sender is None:
        message = build_message(args, body, address)

    try:
        connection = imaplib.IMAP4_SSL(IMAP_HOST, IMAP_PORT, ssl_context=ssl.create_default_context())
    except OSError as exc:
        sys.exit(f"error: cannot reach {IMAP_HOST}: {exc}")

    with connection:
        try:
            connection.login(address, password)
        except imaplib.IMAP4.error as exc:
            sys.exit(
                f"error: login failed ({exc}).\n"
                "Use a Google app password with 2-step verification enabled and IMAP turned on."
            )

        try:
            folder = find_drafts_folder(connection)
        except RuntimeError as exc:
            sys.exit(f"error: {exc}")

        status, response = connection.append(
            folder,
            r"(\Draft)",
            imaplib.Time2Internaldate(time.time()),
            message.as_bytes(),
        )
        if status != "OK":
            detail = response[0] if response else status
            if isinstance(detail, bytes):
                detail = detail.decode("utf-8", "replace")
            sys.exit(f"error: could not create the draft: {detail}")

    print(f"Draft created in '{folder}' for: {', '.join(args.to)}")
    print("It has not been sent. Review it in Gmail > Drafts.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
