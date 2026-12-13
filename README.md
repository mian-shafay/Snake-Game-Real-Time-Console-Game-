# Snake Game – Real-Time Console Game

A classic Snake game that runs in the Windows console (the black command window).
It is written in **x86 Assembly (MASM)** using the **Irvine32** library.

You can play alone or with a friend on the same keyboard.

---

## What the game does

- You control a snake that moves on its own.
- Eat the **red food** to grow longer and earn **10 points**.
- Don't hit the **walls**, the **grey obstacles**, yourself, or the other snake.
- Every **50 points** you go up one **level**, and the snake gets **faster**.
- At **level 3**, **8 obstacles** appear on the board.
- Your **high score** is saved in `highscore.txt`, so it is still there next time you play.

---

## Game modes

When the game starts, press:

| Key | Mode |
|-----|------|
| `1` | **One player** |
| `2` | **Two players** on the same keyboard |

In two-player mode, the snake that crashes loses. If both crash at the same time, it's a **draw**.

---

## Controls

| Action | Player 1 | Player 2 |
|--------|----------|----------|
| Move up | ↑ | `W` |
| Move down | ↓ | `S` |
| Move left | ← | `A` |
| Move right | → | `D` |

| Key | What it does |
|-----|--------------|
| `P` | Pause (press any key to continue) |

**After Game Over:**

| Key | What it does |
|-----|--------------|
| `R` | Play again in the same mode |
| `M` | Go back to the menu |
| `Esc` | Quit the game |

---

## Colours on the board

| Colour | Meaning |
|--------|---------|
| Yellow head, green body | Player 1 |
| Pink head, light blue body | Player 2 |
| Red | Food |
| Grey | Obstacle |

---

## How to run it

### What you need
- **Windows**
- **Visual Studio** (2022 or newer) with the **"Desktop development with C++"** option installed.
  This includes MASM, the assembler that builds the game.

### Steps
1. Download or clone this repo.
2. Make sure all the game files (`.asm`, `.inc`, `.lib` and `.obj`) are in the **same folder** as `Project1.vcxproj`.
3. Open `Project1.vcxproj` in Visual Studio.
   - If Visual Studio asks to **Retarget** the project, click **OK**.
4. At the top, set the build to **Debug** and **x86** (Win32).
5. Press **Ctrl + F5** to build and run the game.

---

## Project files

| File | What it is for |
|------|----------------|
| `main.asm` | Starts the game, shows the menu and runs the main game loop |
| `logic.asm` | Snake movement, crashes, food, levels and obstacles |
| `ui.asm` | Keyboard input, drawing the board, score display and Game Over screen |
| `data.asm` | Game variables, starting setup and saving/loading the high score |
| `debug.asm` | Self tests and debug info (only used while testing, not by the game) |
| `snake.inc` | Shared settings, colours and names that every `.asm` file uses |
| `Irvine32.inc`, `Irvine32.lib`, `Irvine32.obj` | The Irvine32 library (console text, colours, keyboard, delays) |
| `Kernel32.Lib`, `SmallWin.inc`, `VirtualKeys.inc` | Windows functions and key codes used by Irvine32 |
| `Project1.vcxproj`, `Project1.vcxproj.filters` | The Visual Studio project files |
| `highscore.txt` | Stores the best score |

---

## How the game works (short version)

The game repeats these steps many times per second:

1. **Read the keys** – check if a player pressed an arrow or W/A/S/D.
2. **Move the snakes** – each snake moves one step.
3. **Check for crashes** – walls, obstacles, itself or the other snake.
4. **Draw** – update the snakes on screen.
5. **Check for food** – if a snake ate the food, it grows, gets 10 points and new food appears.
6. **Wait a little** – this sets the speed. Higher levels wait less, so the game feels faster.

When a snake crashes, the game saves the high score and shows the Game Over screen.

---

## Guide

Follow these steps to set up and run the game:

1. **Download** the repo.
2. **Unzip** it.
3. **Open** it with **Visual Studio 2026**.
4. Open **Solution Explorer**.
5. Go to **Root → Build Customizations**.
6. ✅ **Check `masm`**.
7. Add the following files from the repo to **Source Files**:
   - `logic.asm`
   - `ui.asm`
   - `data.asm`
   - `debug.asm` *(for self tests)*
   - `main.asm`
8. Press **`F5`** to run. 🎮

---

## Team

| Member | Role | File |
|--------|------|------|
| Wahaj Hussain | Team Lead & Integration | `main.asm` |
| Muhammad Shafay | Core Logic & Algorithms | `logic.asm` |
| Hussain Awan | Input / Output & User Interface | `ui.asm` |
| Falak Humayun Janjua | Data Storage, Arrays & File Handling | `data.asm` |
| Faseeh Ur Rahman | Testing, Debugging & Report | `debug.asm` |
