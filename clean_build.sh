#!/bin/bash

# Script to clean Xcode build artifacts and fix duplicate extension issues

echo "Cleaning Xcode build artifacts..."

# Remove derived data
if [ -d ~/Library/Developer/Xcode/DerivedData ]; then
    echo "Removing DerivedData..."
    rm -rf ~/Library/Developer/Xcode/DerivedData/*
fi

# Remove build folder in project
if [ -d build ]; then
    echo "Removing local build folder..."
    rm -rf build
fi

# Remove module cache
if [ -d ~/Library/Developer/Xcode/DerivedData/ModuleCache.noindex ]; then
    echo "Removing module cache..."
    rm -rf ~/Library/Developer/Xcode/DerivedData/ModuleCache.noindex
fi

echo "Clean complete! Please rebuild your project in Xcode."
