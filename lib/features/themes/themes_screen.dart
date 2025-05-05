import 'package:flutter/material.dart';

import '../../widgets/keyboard_services.dart';




class ThemeScreen extends StatefulWidget {
  @override
  _ThemeScreenState createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  bool _useBackgroundImage = false;
  String _activeTheme = 'Default';

  // List of predefined themes
  final List<Map<String, dynamic>> _themes = [
    {
      'name': 'Default',
      'backgroundColor': '#EEEEEE',
      'keyColor': '#FFFFFF',
      'textColor': '#000000',
      'specialKeyColor': '#DDDDDD',
      'specialKeyTextColor': '#000000',
    },
    {
      'name': 'Dark',
      'backgroundColor': '#121212',
      'keyColor': '#333333',
      'textColor': '#FFFFFF',
      'specialKeyColor': '#555555',
      'specialKeyTextColor': '#FFFFFF',
    },
    {
      'name': 'Orange',
      'backgroundColor': '#5E2C04',
      'keyColor': '#FF7043',
      'textColor': '#FFFFFF',
      'specialKeyColor': '#5E2C04',
      'specialKeyTextColor': '#FFFFFF',
    },
    // Add more themes as needed
  ];

  @override
  void initState() {
    super.initState();
    _loadActiveTheme();
  }

  Future<void> _loadActiveTheme() async {
    final activeTheme = await KeyboardServices.getActiveTheme();
    setState(() {
      _activeTheme = activeTheme;
    });
  }

  Future<void> _applyTheme(Map<String, dynamic> theme) async {
    final success = await KeyboardServices.saveTheme(
      name: theme['name'],
      backgroundColor: theme['backgroundColor'],
      keyColor: theme['keyColor'],
      textColor: theme['textColor'],
      specialKeyColor: theme['specialKeyColor'],
      specialKeyTextColor: theme['specialKeyTextColor'],
    );

    if (success) {
      setState(() {
        _activeTheme = theme['name'];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Theme Applied')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to apply theme')),
      );
    }
  }

  Future<void> _toggleBackgroundImage(bool value) async {
    setState(() {
      _useBackgroundImage = value;
    });

    if (value) {
      await KeyboardServices.pickBackgroundImage();
    } else {
      // Disable background image
      await KeyboardServices.updateKeyboardSettings(
        backgroundColor: _themes.firstWhere((t) => t['name'] == _activeTheme)['backgroundColor'],
        keyColor: _themes.firstWhere((t) => t['name'] == _activeTheme)['keyColor'],
        textColor: _themes.firstWhere((t) => t['name'] == _activeTheme)['textColor'],
        specialKeyColor: _themes.firstWhere((t) => t['name'] == _activeTheme)['specialKeyColor'],
        specialKeyTextColor: _themes.firstWhere((t) => t['name'] == _activeTheme)['specialKeyTextColor'],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Themes'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElevatedButton(
                onPressed: () {
                  // Navigate to create new theme screen
                },
                child: Text('Create New Theme'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Background Image',
                        style: TextStyle(fontSize: 18),
                      ),
                      Switch(
                        value: _useBackgroundImage,
                        onChanged: _toggleBackgroundImage,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Color Themes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to create new theme screen
                    },
                    icon: Icon(Icons.add),
                    label: Text('New'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              // Preview of default theme
              _buildKeyboardPreview(),
              SizedBox(height: 16),
              // List of themes
              ..._themes.map((theme) => _buildThemeCard(theme)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyboardPreview() {
    // Get the active theme
    final activeTheme = _themes.firstWhere(
          (t) => t['name'] == _activeTheme,
      orElse: () => _themes[0],
    );

    // Convert hex colors to Color objects
    final backgroundColor = _hexToColor(activeTheme['backgroundColor']);
    final keyColor = _hexToColor(activeTheme['keyColor']);
    final textColor = _hexToColor(activeTheme['textColor']);
    final specialKeyColor = _hexToColor(activeTheme['specialKeyColor']);

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: "QWERTYUIOP".split('').map((letter) => _buildKey(letter, keyColor, textColor)).toList(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: "ASDFGHJKL".split('').map((letter) => _buildKey(letter, keyColor, textColor)).toList(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildKey("↑", specialKeyColor, textColor),
              ..."ZXCVBNM".split('').map((letter) => _buildKey(letter, keyColor, textColor)).toList(),
              _buildKey("⌫", specialKeyColor, textColor),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildKey("123", specialKeyColor, textColor, width: 60),
              _buildKey("TPL", specialKeyColor, textColor, width: 60),
              _buildKey("space", specialKeyColor, textColor, width: 160),
              _buildKey("↵", specialKeyColor, textColor, width: 60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String text, Color backgroundColor, Color textColor, {double width = 30}) {
    return Container(
      width: width,
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildThemeCard(Map<String, dynamic> theme) {
    final isActive = theme['name'] == _activeTheme;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: isActive ? BorderSide(color: Colors.deepOrange, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _applyTheme(theme),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      theme['name'],
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    // Mini keyboard preview
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: _hexToColor(theme['backgroundColor']),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: "QWERTY".split('').map((letter) => _buildMiniKey(
                                letter,
                                _hexToColor(theme['keyColor']),
                                _hexToColor(theme['textColor'])
                            )).toList(),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: "ASDFGH".split('').map((letter) => _buildMiniKey(
                                letter,
                                _hexToColor(theme['keyColor']),
                                _hexToColor(theme['textColor'])
                            )).toList(),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildMiniKey("123", _hexToColor(theme['specialKeyColor']), _hexToColor(theme['specialKeyTextColor'])),
                              _buildMiniKey("space", _hexToColor(theme['specialKeyColor']), _hexToColor(theme['specialKeyTextColor']), width: 80),
                              _buildMiniKey("↵", _hexToColor(theme['specialKeyColor']), _hexToColor(theme['specialKeyTextColor'])),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive) Icon(Icons.check_circle, color: Colors.deepOrange, size: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniKey(String text, Color backgroundColor, Color textColor, {double width = 20}) {
    return Container(
      width: width,
      height: 20,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _hexToColor(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll('#', '');
    if (hexColor.length == 6) {
      hexColor = 'FF' + hexColor;
    }
    return Color(int.parse(hexColor, radix: 16));
  }
}
