import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math';

class Category {
  final int id;
  final String name;
  final String icon;

  Category({
    this.id = 0,
    this.name = '',
    this.icon = '',
  });

  Category copyWith({
    int? id,
    String? name,
    String? icon,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
    );
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      icon: json['icon'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
    };
  }
}

class Level {
  final int id;
  final String emoji1;
  final String emoji2;
  final String answer;
  final int categoryId;

  Level({
    this.id = 0,
    this.emoji1 = '',
    this.emoji2 = '',
    this.answer = '',
    this.categoryId = 0,
  });

  Level copyWith({
    int? id,
    String? emoji1,
    String? emoji2,
    String? answer,
    int? categoryId,
  }) {
    return Level(
      id: id ?? this.id,
      emoji1: emoji1 ?? this.emoji1,
      emoji2: emoji2 ?? this.emoji2,
      answer: answer ?? this.answer,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      id: json['id'] ?? 0,
      emoji1: json['emoji1'] ?? '',
      emoji2: json['emoji2'] ?? '',
      answer: json['answer'] ?? '',
      categoryId: json['categoryId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'emoji1': emoji1,
      'emoji2': emoji2,
      'answer': answer,
      'categoryId': categoryId,
    };
  }
}

class GameProvider extends ChangeNotifier {
  List<Category> categories = [];
  List<Level> allLevels = [];
  Category? selectedCategory;
  Level? currentLevel;
  int currentLevelIndex = 0;
  int score = 0;
  Set<int> completedLevelIds = {};

  void setCategory(Category cat) {
    selectedCategory = cat;
    currentLevelIndex = 0;
    notifyListeners();
  }

  void loadLevel(Level level) {
    currentLevel = level;
    
    List<Level> filteredLevels = allLevels.where((l) => l.categoryId == selectedCategory?.id).toList();
    currentLevelIndex = filteredLevels.indexWhere((l) => l.id == level.id);
    
    notifyListeners();
  }

  bool checkAnswer(String input) {
    if (currentLevel == null) return false;

    String normalizedInput = input.replaceAll(' ', '').toLowerCase();
    String normalizedAnswer = currentLevel!.answer.replaceAll(' ', '').toLowerCase();

    if (normalizedInput == normalizedAnswer) {
      score += 10;
      completedLevelIds.add(currentLevel!.id);
      notifyListeners();
      return true;
    }
    return false;
  }

  void skipLevel() {
    if (selectedCategory == null) return;

    List<Level> filteredLevels = allLevels.where((l) => l.categoryId == selectedCategory!.id).toList();
    
    if (currentLevelIndex + 1 < filteredLevels.length) {
      loadLevel(filteredLevels[currentLevelIndex + 1]);
    } else {
      // Loop back to first level of category or handle end of game
      loadLevel(filteredLevels[0]);
    }
  }

  List<Level> get levelsForSelectedCategory {
    if (selectedCategory == null) return [];
    return allLevels.where((l) => l.categoryId == selectedCategory!.id).toList();
  }
}

class CategorySelection extends StatelessWidget {
  const CategorySelection({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final categories = gameProvider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Emoji Equation',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: categories.isEmpty
          ? const Center(
              child: Text(
                'No categories available',
                style: TextStyle(fontWeight: FontWeight.w400),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView.separated(
                itemCount: categories.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    onTap: () {
                      context.read<GameProvider>().setCategory(category);
                      Navigator.pushNamed(context, '/levelSelection');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(
                            category.icon,
                            style: const TextStyle(fontSize: 40),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              category.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 18,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class LevelSelection extends StatelessWidget {
  const LevelSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final levels = gameProvider.levelsForSelectedCategory;
    final selectedCategory = gameProvider.selectedCategory;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Level',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  selectedCategory?.icon ?? '',
                  style: TextStyle(fontSize: 24),
                ),
                SizedBox(width: 12),
                Text(
                  selectedCategory?.name ?? 'Unknown Category',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: levels.isEmpty
                ? Center(
                    child: Text(
                      'No levels available for this category',
                      style: TextStyle(fontWeight: FontWeight.w400),
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(20),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: levels.length,
                    itemBuilder: (context, index) {
                      final level = levels[index];
                      final isCompleted = gameProvider.completedLevelIds.contains(level.id);

                      return GestureDetector(
                        onTap: () {
                          context.read<GameProvider>().loadLevel(level);
                          Navigator.pushNamed(context, '/gamePlay');
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isCompleted 
                                ? Colors.green.withOpacity(0.2) 
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCompleted ? Colors.green : Colors.grey.shade300,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted ? Colors.green : Colors.black87,
                                ),
                              ),
                              if (isCompleted)
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class GamePlay extends StatefulWidget {
  @override
  _GamePlayState createState() => _GamePlayState();
}

class _GamePlayState extends State<GamePlay> {
  String _currentInput = '';
  List<String> _letterGrid = [];
  int _lastLevelId = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<GameProvider>();
      if (provider.currentLevel != null) {
        _generateGrid(provider.currentLevel!);
      }
    });
    context.read<GameProvider>().addListener(_onProviderChanged);
  }

  @override
  void dispose() {
    context.read<GameProvider>().removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    final level = context.read<GameProvider>().currentLevel;
    if (level != null && level.id != _lastLevelId) {
      _generateGrid(level);
    }
  }

  void _generateGrid(Level level) {
    String cleanAnswer = level.answer.replaceAll(' ', '').toUpperCase();
    List<String> letters = cleanAnswer.split('');
    const String alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final random = Random();

    while (letters.length < 12) {
      letters.add(alphabet[random.nextInt(alphabet.length)]);
    }
    letters.shuffle();

    setState(() {
      _letterGrid = letters;
      _currentInput = '';
      _lastLevelId = level.id;
    });
  }

  void _onLetterTap(String letter) {
    final level = context.read<GameProvider>().currentLevel;
    if (level == null) return;
    int slotCount = level.answer.replaceAll(' ', '').length;
    if (_currentInput.length < slotCount) {
      setState(() {
        _currentInput += letter;
      });
    }
  }

  void _handleBackspace() {
    if (_currentInput.isNotEmpty) {
      setState(() {
        _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      });
    }
  }

  void _handleSolve() {
    final provider = context.read<GameProvider>();
    if (provider.checkAnswer(_currentInput)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Correct! +10 Points'),
          backgroundColor: Colors.green,
        ),
      );
      provider.skipLevel();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Wrong answer, try again!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final level = provider.currentLevel;

    if (level == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    int slotCount = level.answer.replaceAll(' ', '').length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Emoji Equation'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Level ${provider.currentLevelIndex + 1}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Score: ${provider.score}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 40),
                  Text(
                    '${level.emoji1} + ${level.emoji2} = ?',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 40),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: List.generate(slotCount, (index) {
                      return Container(
                        width: 45,
                        height: 45,
                        margin: EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blueAccent, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            index < _currentInput.length ? _currentInput[index] : '',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 60),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 15,
                        crossAxisSpacing: 15,
                      ),
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        String letter = _letterGrid[index];
                        return InkWell(
                          onTap: () => _onLetterTap(letter),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blueAccent),
                            ),
                            child: Center(
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.backspace, size: 32),
                        onPressed: _handleBackspace,
                      ),
                      SizedBox(width: 20),
                      ElevatedButton(
                        onPressed: _handleSolve,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        ),
                        child: Text('SOLVE', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      SizedBox(width: 20),
                      ElevatedButton(
                        onPressed: () => provider.skipLevel(),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          backgroundColor: Colors.grey,
                        ),
                        child: Text('SKIP', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ],
                  ),
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Victory extends StatelessWidget {
  const Victory({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber.shade300, Colors.orange.shade600],
          ),
        ),
        child: Consumer<GameProvider>(
          builder: (context, gameProvider, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '🏆',
                  style: TextStyle(fontSize: 100),
                ),
                SizedBox(height: 24),
                Text(
                  'VICTORY!',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 4,
                  ),
                ),
                SizedBox(height: 40),
                Container(
                  padding: EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'FINAL SCORE',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${gameProvider.score}',
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'LEVELS COMPLETED',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${gameProvider.completedLevelIds.length} / ${gameProvider.allLevels.length}',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 60),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.orange.shade800,
                    padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 10,
                  ),
                  child: Text(
                    'PLAY AGAIN',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emoji Equation Game',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (context) => CategorySelection());
          case '/levelSelection':
            return MaterialPageRoute(builder: (context) => LevelSelection());
          case '/gamePlay':
            return MaterialPageRoute(builder: (context) => GamePlay());
          case '/victory':
            return MaterialPageRoute(builder: (context) => Victory());
          default:
            return MaterialPageRoute(
              builder: (context) => Scaffold(
                body: Center(child: Text('Route not found')),
              ),
            );
        }
      },
    );
  }
}
