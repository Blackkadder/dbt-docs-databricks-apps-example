#!/usr/bin/env python3
"""
Simple HTTP server to serve dbt documentation.
Usage: python app.py [--port PORT] [--host HOST] [--directory DIR]
"""

import http.server
import socketserver
import argparse
import os
import sys
import urllib.parse
from functools import partial


def create_handler(directory):
    """Create a handler class with the specified directory."""
    
    class DBTDocsHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
        """Custom handler that supports SPA routing and proper MIME types for dbt docs."""
        
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=directory, **kwargs)
        
        def end_headers(self):
            # Add CORS headers for production environments
            self.send_header('Access-Control-Allow-Origin', '*')
            self.send_header('Access-Control-Allow-Methods', 'GET, OPTIONS')
            self.send_header('Access-Control-Allow-Headers', '*')
            # Add security headers
            self.send_header('X-Content-Type-Options', 'nosniff')
            super().end_headers()
        
        def do_OPTIONS(self):
            """Handle CORS preflight requests."""
            self.send_response(200)
            self.end_headers()
        
        def translate_path(self, path):
            """Translate URL path to filesystem path, with SPA routing support."""
            # Parse the path
            parsed_path = urllib.parse.urlparse(path)
            path = parsed_path.path
            
            # Handle root path - serve index.html
            if path == '/' or path == '':
                path = '/index.html'
            
            # Call parent translate_path to get the filesystem path
            translated = super().translate_path(path)
            
            # If the translated path doesn't exist and it's not index.html, 
            # try serving index.html instead (SPA routing)
            if not os.path.exists(translated) and not translated.endswith('index.html'):
                # Try to serve index.html instead
                index_path = super().translate_path('/index.html')
                if os.path.exists(index_path):
                    return index_path
            
            return translated
        
        def guess_type(self, path):
            """Override to ensure proper MIME types for dbt docs."""
            mimetype = super().guess_type(path)
            
            # Ensure JSON files are served with correct MIME type
            if path.endswith('.json'):
                return 'application/json'
            
            # Ensure JS files are served correctly
            if path.endswith('.js'):
                return 'application/javascript'
            
            # Ensure CSS files are served correctly
            if path.endswith('.css'):
                return 'text/css'
            
            return mimetype
    
    return DBTDocsHTTPRequestHandler


def main():
    # Get port from environment variable (set by Databricks) or use default
    default_port = int(os.environ.get('PORT', 8000))
    
    parser = argparse.ArgumentParser(description='Serve dbt documentation')
    parser.add_argument('--port', type=int, default=default_port, help=f'Port to serve on (default: {default_port})')
    parser.add_argument('--host', type=str, default='0.0.0.0', help='Host to bind to (default: 0.0.0.0)')
    parser.add_argument('--directory', type=str, default='target', help='Directory to serve (default: target)')
    
    args = parser.parse_args()
    
    # Change to the directory containing this script
    script_dir = os.path.dirname(os.path.abspath(__file__))
    os.chdir(script_dir)
    
    # Resolve the target directory to an absolute path
    target_dir = os.path.abspath(args.directory)
    
    # Check if target directory exists
    if not os.path.exists(target_dir):
        print(f"Error: Directory '{target_dir}' not found!")
        print(f"Please run 'dbt docs generate' first.")
        sys.exit(1)
    
    # Check if index.html exists
    index_path = os.path.join(target_dir, 'index.html')
    if not os.path.exists(index_path):
        print(f"Error: index.html not found in '{target_dir}'!")
        print(f"Please run 'dbt docs generate' first.")
        sys.exit(1)
    
    print(f"Serving files from: {target_dir}")
    print(f"Index file: {index_path}")
    
    # Create handler with the target directory
    Handler = create_handler(target_dir)
    
    with socketserver.TCPServer((args.host, args.port), Handler) as httpd:
        print(f"Serving dbt docs at http://{args.host}:{args.port}")
        print("Press Ctrl+C to stop the server")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nServer stopped.")

if __name__ == '__main__':
    main()

