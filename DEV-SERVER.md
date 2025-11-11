# Development Server Guide

The Racket SSG includes a built-in development server with file watching and live reload functionality, eliminating the need for external tools like Python's HTTP server.

## Quick Start

```bash
racket main.rkt serve
```

Visit http://localhost:8000 and start editing your content!

## Features

### 🔄 Automatic File Watching

The dev server watches:
- **Content directory**: All Markdown files and subdirectories
- **Configuration file**: Your Racket config file

When any watched file changes, the site automatically regenerates.

### 🚀 Live Reload

Your browser automatically refreshes when the site regenerates. No manual refresh needed!

The live reload works by:
1. Injecting a small JavaScript snippet into HTML pages
2. Polling a special endpoint every 2 seconds
3. Reloading the page when changes are detected

### 📝 Error Handling

Build errors are displayed in the terminal without crashing the server:

```
→ Regenerating site...
✗ Error: parse error in front-matter.rkt

Development server continues running...
```

Fix the error, save, and the site will rebuild automatically.

### ⚡ Smart Debouncing

The server debounces rapid changes with a 1-second cooldown, preventing excessive rebuilds when you save multiple files quickly.

## Usage

### Basic Usage

```bash
# Use default config (config.rkt) and port (8000)
racket main.rkt serve

# Custom configuration file
racket main.rkt serve -c my-site-config.rkt

# Custom port
racket main.rkt serve -p 3000

# Custom host (bind to all interfaces)
racket main.rkt serve --host 0.0.0.0

# All together
racket main.rkt serve -c blog-config.rkt -p 4000 --host 0.0.0.0
```

### Options

| Option | Short | Default | Description |
|--------|-------|---------|-------------|
| `--config` | `-c` | `config.rkt` | Configuration file path |
| `--port` | `-p` | `8000` | Port number to listen on |
| `--host` | | `127.0.0.1` | Host address to bind to |

## Development Workflow

### Recommended Workflow

1. **Start the server** in one terminal:
   ```bash
   racket main.rkt serve
   ```

2. **Open your browser** to http://localhost:8000

3. **Edit content** in your favorite editor:
   ```bash
   # In another terminal
   code content/my-post.md
   ```

4. **Save** → Watch the browser refresh automatically!

5. **Check the terminal** for generation status and any errors

### What Gets Watched

```
content/                    ← All files recursively
├── post1.md               ← Watched
├── post2.md               ← Watched
└── drafts/
    └── draft.md           ← Watched

config.rkt                  ← Watched
```

### What Triggers Regeneration

- Creating a new Markdown file
- Editing an existing Markdown file
- Deleting a Markdown file
- Modifying the configuration file
- Changing template functions in config

### What's Ignored

- Temporary files (`~`, `#`)
- Hidden files (`.`)
- The output directory (`public/`)

## Technical Details

### File Watching Implementation

The dev server uses the `file-watchers` package with `robust-watch`, which:
- Works cross-platform (Linux, macOS, Windows)
- Uses polling (not inotify/fsevents) for compatibility
- Checks for changes periodically
- Reports `'add`, `'change`, and `'remove` events

### Web Server

Built on Racket's `web-server-lib`:
- Serves static files from the output directory
- Injects live reload script into HTML pages
- Provides special endpoint for live reload checks
- Handles MIME types automatically

### Live Reload Mechanism

1. **Script Injection**: HTML files get a small script before `</body>`:
   ```javascript
   fetch('/__dev__/check')
     .then(r => r.json())
     .then(d => {
       if (d.timestamp * 1000 > lastCheck) {
         location.reload();
       }
     });
   ```

2. **Check Endpoint**: `/__dev__/check` returns:
   ```json
   { "timestamp": 1706234567 }
   ```

3. **Polling**: Script checks every 2 seconds
4. **Reload**: If timestamp changed, page reloads

## Performance

The dev server is optimized for development:

- **Startup**: < 1 second
- **File watching**: Minimal CPU usage
- **Regeneration**: As fast as build mode
- **Live reload**: 2-second latency

For production builds, use `build` mode:
```bash
racket main.rkt build
```

## Troubleshooting

### Server won't start

**Problem**: Port already in use

**Solution**: Use a different port
```bash
racket main.rkt serve -p 3001
```

### Changes not detected

**Problem**: Files not being watched

**Solutions**:
- Ensure files are in the content directory specified in config
- Check file permissions
- Look for errors in terminal output
- Try restarting the server

### Browser not reloading

**Problem**: Live reload not working

**Solutions**:
- Check browser console for errors
- Ensure JavaScript is enabled
- Try hard refresh (Ctrl+F5)
- Check that HTML files are being served (not opened as file://)

### Build errors

**Problem**: Site won't regenerate after error

**Solution**: The server continues running after errors. Fix the error in your editor and save again. Check terminal for specific error messages.

## Comparison to Other Tools

### vs. Python HTTP Server

| Feature | Racket Dev Server | Python HTTP Server |
|---------|-------------------|-------------------|
| Installation | `raco pkg install file-watchers` | `python -m http.server` |
| File watching | ✅ Built-in | ❌ Manual tools needed |
| Live reload | ✅ Built-in | ❌ External tool needed |
| Auto-rebuild | ✅ Yes | ❌ No |
| Error handling | ✅ Graceful | ❌ N/A |

### vs. Hugo Server

| Feature | Racket Dev Server | Hugo Server |
|---------|-------------------|-------------|
| Language | Racket | Go |
| File watching | ✅ Yes | ✅ Yes |
| Live reload | ✅ Yes | ✅ Yes |
| Speed | Fast | Very Fast |
| Extensibility | ✅ Full Racket | Limited |

## Advanced Usage

### Serving on Network

Make your dev site accessible to other devices on your network:

```bash
# Find your IP address (e.g., 192.168.1.100)
racket main.rkt serve --host 0.0.0.0 -p 8000

# Access from other devices:
# http://192.168.1.100:8000
```

⚠️ Warning: Only do this on trusted networks!

### Multiple Projects

Run multiple dev servers on different ports:

```bash
# Terminal 1: Project A
cd ~/blog-a
racket main.rkt serve -p 8000

# Terminal 2: Project B
cd ~/blog-b
racket main.rkt serve -p 8001
```

### Custom Workflows

Combine with other tools:

```bash
# Watch and rebuild CSS in one terminal
cd styles && sass --watch style.scss:../public/style.css

# Run dev server in another
racket main.rkt serve
```

## Production Deployment

The dev server is **not** for production use. For production:

1. **Build** the site:
   ```bash
   racket main.rkt build
   ```

2. **Deploy** the `public/` directory to:
   - Static hosting (Netlify, Vercel, GitHub Pages)
   - CDN (CloudFlare, Fastly)
   - Web server (nginx, Apache)
   - Object storage (S3, GCS)

## Tips and Tricks

### 1. Open in Browser Automatically

```bash
# macOS
racket main.rkt serve && open http://localhost:8000

# Linux
racket main.rkt serve && xdg-open http://localhost:8000

# Windows
racket main.rkt serve && start http://localhost:8000
```

### 2. Background Server

```bash
# Run in background (Unix)
racket main.rkt serve > /dev/null 2>&1 &

# Get the process ID
echo $!

# Kill later
kill <pid>
```

### 3. Custom Port Per Project

Add to your project's README:

```bash
# This project uses port 8001
racket main.rkt serve -p 8001
```

### 4. Watch Specific Files

The dev server watches everything in content/ and the config file. If you need more control, you can modify `dev-server.rkt`.

### 5. Debugging

Enable verbose output by checking the terminal. The server logs:
- File changes detected
- Regeneration start/complete
- Any errors encountered

## Next Steps

- Read the [ARCHITECTURE.md](ARCHITECTURE.md) to understand how the dev server works
- Customize templates in your config file
- Explore the [XEXPR-GUIDE.md](XEXPR-GUIDE.md) for template patterns
- Check [YAML-EXAMPLES.md](YAML-EXAMPLES.md) for front matter ideas

Happy developing! 🚀
-e 

---

