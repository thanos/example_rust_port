use std::io::{self, BufRead, Write};
use std::sync::{Arc, Mutex};
use std::thread;
use std::sync::mpsc;

#[derive(Debug)]
struct Command {
    name: String,
    args: Vec<String>,
}

impl Command {
    fn parse(input: &str) -> Option<Self> {
        let parts: Vec<&str> = input.trim().split_whitespace().collect();
        if parts.is_empty() {
            return None;
        }
        
        let name = parts[0].to_string();
        let args = parts[1..].iter().map(|s| s.to_string()).collect();
        
        Some(Command { name, args })
    }
    
    fn execute(&self) -> String {
        match self.name.as_str() {
            "echo" => {
                if self.args.is_empty() {
                    "".to_string()
                } else {
                    self.args.join(" ")
                }
            }
            "reverse" => {
                if self.args.is_empty() {
                    "".to_string()
                } else {
                    self.args.join(" ").chars().rev().collect()
                }
            }
            "uppercase" => {
                if self.args.is_empty() {
                    "".to_string()
                } else {
                    self.args.join(" ").to_uppercase()
                }
            }
            "lowercase" => {
                if self.args.is_empty() {
                    "".to_string()
                } else {
                    self.args.join(" ").to_lowercase()
                }
            }
            "count" => {
                self.args.len().to_string()
            }
            "join" => {
                if self.args.is_empty() {
                    "".to_string()
                } else {
                    self.args.join("|")
                }
            }
            "help" => {
                "Available commands: echo, reverse, uppercase, lowercase, count, join, help".to_string()
            }
            _ => {
                format!("Unknown command: {}. Type 'help' for available commands.", self.name)
            }
        }
    }
}

fn main() {
    let stdin = io::stdin();
    let stdout = Arc::new(Mutex::new(io::stdout()));
    let mut reader = stdin.lock();
    let mut buffer = String::new();

    // Create a channel for communication between reader and worker threads
    let (tx, rx) = mpsc::channel::<String>();
    let stdout_clone = Arc::clone(&stdout);

    // Spawn worker thread to handle message processing
    let worker_handle = thread::spawn(move || {
        for message in rx {
            let message = message.trim();
            if !message.is_empty() {
                // Parse and execute command
                let response = if let Some(cmd) = Command::parse(message) {
                    cmd.execute()
                } else {
                    "Error: Empty command".to_string()
                };
                
                // Send response back
                if let Err(_) = writeln!(stdout_clone.lock().unwrap(), "{}", response) {
                    // If we can't write to stdout, exit gracefully
                    break;
                }
                if let Err(_) = stdout_clone.lock().unwrap().flush() {
                    // If we can't flush stdout, exit gracefully
                    break;
                }
            }
        }
    });

    // Main thread reads from stdin and sends messages to worker
    while let Ok(n) = reader.read_line(&mut buffer) {
        if n == 0 {
            // EOF reached, exit
            break;
        }

        // Send message to worker thread
        if let Err(_) = tx.send(buffer.clone()) {
            // If we can't send to worker, exit gracefully
            break;
        }

        // Clear the buffer for the next read
        buffer.clear();
    }

    // Drop the sender to close the channel
    drop(tx);

    // Wait for worker thread to finish
    let _ = worker_handle.join();
}
