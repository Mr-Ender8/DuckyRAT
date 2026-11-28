# AutoIt Compile GitHub Action

This repository contains a GitHub Action that automatically compiles `autoit.au3` into a standalone Windows executable (`autoit.exe`).

## How it works

1. **Trigger**  
   The workflow runs on:
   - Push to `main` or `master` (only when `autoit.au3` or the workflow file changes)
   - Pull requests targeting `main`/`master`
   - Manual trigger (`workflow_dispatch`)

2. **Locate the source**  
   It looks for a file named exactly `autoit.au3` in the **root** of the repository.

3. **Install AutoIt**  
   Downloads the official AutoIt installer and installs it silently on a Windows runner.

4. **Compile**  
   Uses `Aut2Exe` to convert `autoit.au3` → `autoit.exe`  
   The compiled executable is saved in the **same directory** as the source file.

5. **Upload**  
   Uploads the compiled `autoit.exe` as a downloadable artifact.

## Usage

1. Place your AutoIt script in the repository root and name it:
