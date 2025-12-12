import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SnakeApp());
}

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snake',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const SnakeHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SnakeHome extends StatefulWidget {
  const SnakeHome({super.key});

  @override
  State<SnakeHome> createState() => _SnakeHomeState();
}

enum Direction { up, down, left, right }

class _SnakeHomeState extends State<SnakeHome> {
  static const int rows = 20;
  static const int columns = 20;
  static const int initialSpeedMs = 200;

  final Random _random = Random();

  late Timer _timer;
  List<Point<int>> snake = [];
  Point<int> food = const Point(-1, -1);
  Direction direction = Direction.right;
  bool isRunning = false;
  int speedMs = initialSpeedMs;
  int score = 0;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    snake = [
      Point(columns ~/ 2, rows ~/ 2),
      Point(columns ~/ 2 - 1, rows ~/ 2),
      Point(columns ~/ 2 - 2, rows ~/ 2),
    ];
    direction = Direction.right;
    score = 0;
    speedMs = initialSpeedMs;
    _spawnFood();
    _startTimer();
    setState(() {
      isRunning = true;
    });
  }

  void _startTimer() {
    _timer.cancel();
    _timer = Timer.periodic(Duration(milliseconds: speedMs), (_) {
      _update();
    });
  }

  void _spawnFood() {
    while (true) {
      final p = Point(_random.nextInt(columns), _random.nextInt(rows));
      if (!snake.contains(p)) {
        food = p;
        break;
      }
    }
  }

  void _update() {
    final head = snake.first;
    Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, (head.y - 1 + rows) % rows);
        break;
      case Direction.down:
        newHead = Point(head.x, (head.y + 1) % rows);
        break;
      case Direction.left:
        newHead = Point((head.x - 1 + columns) % columns, head.y);
        break;
      case Direction.right:
      default:
        newHead = Point((head.x + 1) % columns, head.y);
        break;
    }

    if (snake.contains(newHead)) {
      _gameOver();
      return;
    }

    setState(() {
      snake.insert(0, newHead);
      if (newHead == food) {
        score += 10;
        if (speedMs > 60) {
          speedMs = max(60, speedMs - 5);
          _startTimer();
        }
        _spawnFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _gameOver() {
    _timer.cancel();
    setState(() {
      isRunning = false;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Game Over'),
        content: Text('Pontuação: $score'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startNewGame();
            },
            child: const Text('Reiniciar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _changeDirection(Direction newDirection) {
    if ((direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left) ||
        (direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up)) {
      return;
    }
    setState(() {
      direction = newDirection;
    });
  }

  Offset _dragStart = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double gridSize = min(screenWidth, 600);
    final double cellSize = gridSize / columns;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake - Flutter'),
        actions: [
          Center(
            child: Text(
              'Score: $score  ',
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
      body: RawKeyboardListener(
        autofocus: true,
        focusNode: FocusNode(),
        onKey: (event) {
          if (event.runtimeType.toString() == 'RawKeyDownEvent') {
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.arrowUp) _changeDirection(Direction.up);
            if (key == LogicalKeyboardKey.arrowDown) _changeDirection(Direction.down);
            if (key == LogicalKeyboardKey.arrowLeft) _changeDirection(Direction.left);
            if (key == LogicalKeyboardKey.arrowRight) _changeDirection(Direction.right);
          }
        },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: gridSize,
                height: gridSize,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  border: Border.all(color: Colors.grey[800]!),
                ),
                child: Stack(
                  children: [
                    for (int y = 0; y < rows; y++)
                      for (int x = 0; x < columns; x++)
                        Positioned(
                          left: x * cellSize,
                          top: y * cellSize,
                          width: cellSize,
                          height: cellSize,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black12, width: 0.2),
                            ),
                          ),
                        ),

                    Positioned(
                      left: food.x * cellSize,
                      top: food.y * cellSize,
                      width: cellSize,
                      height: cellSize,
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),

                    for (int i = 0; i < snake.length; i++)
                      Positioned(
                        left: snake[i].x * cellSize,
                        top: snake[i].y * cellSize,
                        width: cellSize,
                        height: cellSize,
                        child: Container(
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: i == 0 ? Colors.greenAccent : Colors.green,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  if (!isRunning) _startNewGame();
                },
                child: const Text("Reiniciar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
