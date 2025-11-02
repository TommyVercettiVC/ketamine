# Ketamine Enhanced v2.0

An advanced Roblox remote spy and analysis tool with modern architecture, enhanced features, and improved performance.

## 🚀 Features

### Core Functionality
- **Advanced Remote Spy**: Monitor and analyze remote function calls with filtering, replay capabilities, and detailed statistics
- **Enhanced Script Scanner**: Scan and analyze scripts with pattern matching, security assessment, and decompilation
- **Event Spy**: Monitor bindable events and connections with comprehensive tracking
- **HTTP Spy**: Intercept and analyze HTTP requests with detailed logging
- **Memory Scanner**: Search and monitor memory values with advanced filtering

### Modern Architecture
- **Modular Design**: Clean separation of concerns with independent modules
- **Performance Monitoring**: Built-in performance tracking and memory management
- **Advanced Logging**: Structured logging with multiple levels and filtering
- **Security Features**: Anti-detection mechanisms and stealth capabilities
- **Theme System**: Customizable UI themes with animations and responsive design

### Enhanced UI/UX
- **Modern Interface**: Clean, responsive design with smooth animations
- **Tabbed Layout**: Organized interface with dedicated tabs for each feature
- **Real-time Updates**: Live data updates with efficient rendering
- **Customizable Themes**: Dark, light, and neon themes with custom theme support
- **Responsive Design**: Adapts to different screen sizes and resolutions

## 📋 Requirements

### Executor Requirements
- `hookfunction` - For function hooking
- `hookmetamethod` - For metamethod hooking  
- `getnamecallmethod` - For namecall detection
- `getscripts` - For script discovery (optional)
- `decompile` - For script decompilation (optional)
- `getscriptbytecode` - For bytecode analysis (optional)

### Recommended Executors
- Synapse X
- Script-Ware
- Krnl
- Oxygen U

## 🛠️ Installation

### Method 1: Direct Load (Recommended)
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/TommyVercettiVC/ketamine/main/ketamine-enhanced.lua"))()
```

### Method 2: Manual Installation
1. Download the `ketamine-enhanced.lua` file
2. Load it in your executor:
```lua
loadstring(readfile("ketamine-enhanced.lua"))()
```

### Method 3: Build from Source
1. Clone the repository
2. Run the build script:
```bash
lua build.lua --minify --output=ketamine-enhanced.lua
```

## 🎮 Usage

### Basic Usage
The tool will automatically start when loaded. Use the GUI to navigate between different spy modules.

### Remote Spy
1. Navigate to the "Remote Spy" tab
2. Click "Start" to begin monitoring
3. View incoming and outgoing remote calls in real-time
4. Click on any log entry to view detailed information
5. Use filters to focus on specific remotes or call types

### Script Scanner
1. Navigate to the "Script Scanner" tab
2. Configure scan options (include core scripts, auto-decompile, etc.)
3. Click "Start Scan" to begin scanning
4. View results with security scores and pattern matches
5. Click on any result to view detailed analysis

### Settings
1. Navigate to the "Settings" tab
2. Customize themes, performance settings, and feature options
3. Settings are automatically saved and restored

## 🔧 Configuration

### Settings File
The tool uses a comprehensive settings system with the following categories:

- **General Settings**: Version, debug mode, auto-save, theme
- **Performance Settings**: Max logs, decompile limit, refresh rate, memory limit
- **UI Settings**: Window size, transparency, animations, font size
- **Spy Settings**: Individual configuration for each spy module
- **Security Settings**: Anti-detection features and stealth mode
- **Logging Settings**: Log levels, file size limits, backup count

### Custom Themes
Create custom themes by modifying the theme configuration:

```lua
local customTheme = {
    name = "Custom",
    colors = {
        primary = Color3.fromRGB(50, 50, 60),
        accent = Color3.fromRGB(120, 180, 255),
        -- ... other colors
    },
    -- ... other theme properties
}
```

## 🛡️ Security Features

### Anti-Detection
- Environment spoofing to hide from detection scripts
- Function hook protection to prevent interference
- Memory hiding to avoid garbage collection detection
- Script detection evasion for stealth operation

### Stealth Mode
Enable stealth mode for maximum protection:
```lua
ketamine.security:enableStealthMode()
```

## 📊 Performance

### Optimizations
- Efficient memory management with automatic garbage collection
- Object pooling for reduced allocation overhead
- Debounced and throttled operations for smooth performance
- Lazy loading of modules and components

### Monitoring
- Real-time memory usage tracking
- Performance metrics and benchmarking
- CPU usage monitoring
- Network request tracking

## 🐛 Troubleshooting

### Common Issues

**"Module not found" errors**
- Ensure all required files are present
- Check file paths and permissions
- Try rebuilding from source

**"Hook functions not available" errors**
- Your executor doesn't support required functions
- Try a different executor from the recommended list
- Some features may be unavailable

**Performance issues**
- Reduce max logs setting
- Disable animations in settings
- Enable memory optimization features

**UI not displaying correctly**
- Check screen resolution and scaling
- Try different themes
- Reset UI settings to defaults

### Debug Mode
Enable debug mode for detailed logging:
```lua
ketamine.settings:set("debug_mode", true)
```

## 🤝 Contributing

### Development Setup
1. Clone the repository
2. Install Lua development tools
3. Run tests: `lua tests/run_tests.lua`
4. Build: `lua build.lua`

### Code Style
- Use consistent indentation (4 spaces)
- Add comprehensive comments
- Follow modular architecture patterns
- Include error handling and logging

### Submitting Changes
1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## 📝 Changelog

### v2.0.0 (Current)
- Complete rewrite with modular architecture
- Enhanced Remote Spy with filtering and replay
- Advanced Script Scanner with pattern matching
- Modern UI with themes and animations
- Performance monitoring and optimization
- Security features and anti-detection
- Comprehensive logging system

### v1.3 (Original)
- Added changelogs and memory scanner
- Fixed HTTP spy errors
- Improved script scanner performance
- Added unavailable page detection

### v1.2 (Original)
- Fixed script scanner lag issues
- Added argument hooking capabilities
- Performance improvements

### v1.1 (Original)
- Renamed from CSpy to Ketamine
- Added Script Scanner and HTTP Spy

### v1.0 (Original)
- Initial release as CSpy
- Basic remote and event spy functionality

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Original Authors**: tenP, spekT, TommyVercettiVC for the original Ketamine
- **Community**: Roblox exploiting community for feedback and testing
- **Contributors**: All contributors who helped improve the tool

## ⚠️ Disclaimer

This tool is for educational and research purposes only. Use responsibly and in accordance with Roblox's Terms of Service. The authors are not responsible for any misuse of this software.

## 📞 Support

- **Issues**: Report bugs and request features on GitHub Issues
- **Discord**: Join our community Discord server
- **Documentation**: Check the wiki for detailed documentation

---

**Ketamine Enhanced v2.0** - The most advanced Roblox analysis tool available.