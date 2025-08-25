#!/bin/bash

# Test script for Rust Port Example
# This script demonstrates how the Rust executable works

echo "🧪 Testing Rust Port Executable"
echo "================================"

# Test 1: Single message echo
echo -e "\n📤 Test 1: Single message echo"
echo "Hello from shell!" | native/rust_port_example/target/release/rust_port_example

# Test 2: Multiple messages
echo -e "\n📤 Test 2: Multiple messages"
(
echo "First message"
echo "Second message"
echo "Third message"
) | native/rust_port_example/target/release/rust_port_example

# Test 3: Empty message handling
echo -e "\n📤 Test 3: Empty message handling"
echo "" | native/rust_port_example/target/release/rust_port_example

# Test 4: Special characters
echo -e "\n📤 Test 4: Special characters"
echo "Hello, World! 🌍" | native/rust_port_example/target/release/rust_port_example

echo -e "\n✅ All tests completed!"
echo -e "\n💡 This demonstrates how the Rust executable will work with Elixir ports:"
echo "   - Elixir sends messages via stdin"
echo "   - Rust processes and echoes them back via stdout"
echo "   - Elixir receives the responses through the port"
