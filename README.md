# COAL-Project
# 🅿️ Parking Management System
x86 Assembly (MASM) | Irvine32 | Windows 32-bit

A console-based parking system with admin login, vehicle entry/removal, plate validation, and revenue tracking.

---

## Login
| Admin ID | Password |
|----------|----------|
| `Coal Project` | `OwaisGOAT` |
> 3 failed attempts = session locked

---

## Vehicle Types & Pricing

| Type    | Format    | Fee   |
|---------|-----------|-------|
| Rikshaw | `AA-000`  | $20   |
| Car     | `AAA-000` | $50   |
| Bus     | `AA-0000` | $100  |

---

## Features
- Max 10 vehicles, duplicate plate detection
- Add, remove, search vehicles
- Live revenue & capacity tracking
- Full record reset

---

## Requirements
- MASM assembler + Irvine32 library
- Visual Studio (or compatible MASM toolchain)
- Windows 32-bit
