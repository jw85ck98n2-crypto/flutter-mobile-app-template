import 'package:flutter/material.dart';

class GameMenuScreen extends StatelessWidget {
  const GameMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade900,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Game title
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 50),
                decoration: BoxDecoration(
                  color: Colors.blue.shade800.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyan, width: 2),
                ),
                child: const Column(
                  children: [
                    Text(
                      'RIVER SIDE',
                      style: TextStyle(
                        color: Colors.cyan,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            offset: Offset(2, 2),
                            blurRadius: 4,
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'ADVENTURE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            offset: Offset(2, 2),
                            blurRadius: 4,
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Menu buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    _buildMenuButton(
                      context,
                      'PLAY',
                      Icons.play_arrow,
                      Colors.green,
                      () => _startGame(context),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context,
                      'HIGH SCORES',
                      Icons.leaderboard,
                      Colors.orange,
                      () => _showHighScores(context),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context,
                      'SETTINGS',
                      Icons.settings,
                      Colors.blue,
                      () => _showSettings(context),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context,
                      'ABOUT',
                      Icons.info_outline,
                      Colors.purple,
                      () => _showAbout(context),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Version info
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 24),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: Colors.white, width: 2),
          ),
          elevation: 8,
          shadowColor: Colors.black.withOpacity(0.3),
        ),
      ),
    );
  }

  void _startGame(BuildContext context) {
    Navigator.of(context).pushNamed('/game');
  }

  void _showHighScores(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('High Scores'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildScoreRow(1, '---', 0),
            _buildScoreRow(2, '---', 0),
            _buildScoreRow(3, '---', 0),
            _buildScoreRow(4, '---', 0),
            _buildScoreRow(5, '---', 0),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.volume_up),
              title: Text('Sound'),
              trailing: Icon(Icons.check),
            ),
            ListTile(
              leading: Icon(Icons.music_note),
              title: Text('Music'),
              trailing: Icon(Icons.check),
            ),
            ListTile(
              leading: Icon(Icons.vibration),
              title: Text('Vibration'),
              trailing: Icon(Icons.close),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'River Side Adventure',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.directions_boat, size: 48),
      children: const [
        Text('Navigate your boat down the endless river!'),
        Text('Avoid obstacles and collect coins to score points.'),
        Text('Collect power-ups to gain special abilities.'),
        SizedBox(height: 20),
        Text('Controls:'),
        Text('• Tap to move your boat'),
        Text('• Use keyboard arrows for desktop'),
        Text('• Press P or Space to pause'),
      ],
    );
  }
}

Widget _buildScoreRow(int rank, String name, int score) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(
          '$rank.',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Text(
          score.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    ),
  );
}