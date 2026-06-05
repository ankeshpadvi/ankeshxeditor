#!/bin/bash

# Flutter Setup Script for AnkeshX Editor

echo "Setting up Flutter for AnkeshX Editor..."

# Check if Flutter is already installed
if command -v flutter &> /dev/null; then
    echo "Flutter is already installed!"
    flutter --version
else
    echo "Flutter not found. Installing Flutter..."
    
    # Download Flutter SDK
    cd ~
    wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.19.6-stable.tar.xz
    
    # Extract Flutter
    tar xf flutter_linux_3.19.6-stable.tar.xz
    
    # Add Flutter to PATH
    export PATH="$PATH:$HOME/flutter/bin"
    echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
    
    # Clean up
    rm flutter_linux_3.19.6-stable.tar.xz
    
    echo "Flutter installed successfully!"
fi

# Navigate to project directory
cd /home/ankeshpadvi/AnkeshX/ankeshxeditor

# Install dependencies
echo "Installing Flutter dependencies..."
flutter pub get

# Run the app
echo "Starting the app..."
flutter run
