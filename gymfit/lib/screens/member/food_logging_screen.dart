import 'package:flutter/material.dart';
import 'package:gymfit/config/theme_config.dart';
import 'package:gymfit/models/nutrition.dart';
import 'package:gymfit/services/nutrition_service.dart';

class FoodLoggingScreen extends StatefulWidget {
  const FoodLoggingScreen({super.key});

  @override
  State<FoodLoggingScreen> createState() => _FoodLoggingScreenState();
}

class _FoodLoggingScreenState extends State<FoodLoggingScreen> {
  final NutritionService _nutritionService = NutritionService();
  DailyFoodLog? _dailyLog;
  List<FoodItem> _allFoods = [];
  List<FoodItem> _filteredFoods = [];
  List<Map<String, dynamic>> _weekHistory = [];
  bool _isLoading = true;
  bool _showHistory = false;
  String _selectedCategory = 'ALL';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadWeekHistory();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final dailyLog = await _nutritionService.getTodaysFoodLog();
      final foods = await _nutritionService.getFoodItems();

      setState(() {
        _dailyLog = dailyLog;
        _allFoods = foods;
        _filteredFoods = foods;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  Future<void> _loadWeekHistory() async {
    try {
      final history = await _nutritionService.getFoodLogHistory(days: 7);
      setState(() {
        _weekHistory = history;
      });
    } catch (e) {
      print('Error loading history: $e');
    }
  }

  void _toggleHistoryView() {
    setState(() {
      _showHistory = !_showHistory;
    });
  }

  void _filterFoods(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredFoods = _allFoods
            .where((food) => 
                _selectedCategory == 'ALL' || 
                food.category == _selectedCategory)
            .toList();
      } else {
        _filteredFoods = _allFoods
            .where((food) => 
                food.name.toLowerCase().contains(query.toLowerCase()) &&
                (_selectedCategory == 'ALL' || food.category == _selectedCategory))
            .toList();
      }
    });
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
    _filterFoods(_searchController.text);
  }

  Future<void> _addFoodToLog(FoodItem food) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _AddFoodDialog(food: food),
    );

    if (result != null) {
      try {
        await _nutritionService.addFoodToLog(
          foodItemId: food.id,
          quantityG: result['quantity'],
          mealType: result['mealType'],
        );

        await _loadData();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added ${food.name} to your log'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _removeFoodFromLog(int logId) async {
    try {
      await _nutritionService.removeFoodFromLog(logId);
      await _loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Food removed from log'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _addCustomFood() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const _AddCustomFoodDialog(),
    );

    if (result != null) {
      try {
        await _nutritionService.addFoodToLog(
          foodItemId: result['food_item_id'],
          quantityG: result['quantity'],
          mealType: result['mealType'],
          customFoodData: result['custom_food_data'],
        );

        await _loadData();
        await _loadWeekHistory();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added ${result['food_name']} (${result['calories']} cal) to your log'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Food Log'),
        actions: [
          IconButton(
            icon: Icon(_showHistory ? Icons.today : Icons.history),
            tooltip: _showHistory ? 'Today\'s Log' : 'View History',
            onPressed: _toggleHistoryView,
          ),
          IconButton(
            icon: const Icon(Icons.add_box),
            tooltip: 'Add Custom Food',
            onPressed: _addCustomFood,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadData();
              _loadWeekHistory();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _showHistory
              ? _buildHistoryView()
              : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Today's Calorie Summary
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ThemeConfig.secondaryColor.withOpacity(0.8),
                          ThemeConfig.secondaryColor,
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Today's Total Calories",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_dailyLog?.totalCalories ?? 0}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_dailyLog?.loggedFoods.length ?? 0} food items logged',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Today's Food Log
                  if (_dailyLog != null && _dailyLog!.loggedFoods.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        "Today's Food Intake",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _dailyLog!.loggedFoods.length,
                      itemBuilder: (context, index) {
                        final log = _dailyLog!.loggedFoods[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getMealTypeColor(log.mealType),
                              child: Icon(
                                _getMealTypeIcon(log.mealType),
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            title: Text(log.foodItem.name),
                            subtitle: Text(
                              '${log.quantityG.toStringAsFixed(0)}g • ${log.calories} cal',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeFoodFromLog(log.id!),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Add Food Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Food',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        
                        // Search Bar
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search foods...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      _filterFoods('');
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: _filterFoods,
                        ),
                        const SizedBox(height: 12),

                        // Category Filter
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _CategoryChip(
                                label: 'All',
                                isSelected: _selectedCategory == 'ALL',
                                onTap: () => _filterByCategory('ALL'),
                              ),
                              _CategoryChip(
                                label: 'Breakfast',
                                isSelected: _selectedCategory == 'GRAINS',
                                onTap: () => _filterByCategory('GRAINS'),
                              ),
                              _CategoryChip(
                                label: 'Protein',
                                isSelected: _selectedCategory == 'PROTEIN',
                                onTap: () => _filterByCategory('PROTEIN'),
                              ),
                              _CategoryChip(
                                label: 'Vegetables',
                                isSelected: _selectedCategory == 'VEGETABLES',
                                onTap: () => _filterByCategory('VEGETABLES'),
                              ),
                              _CategoryChip(
                                label: 'Snacks',
                                isSelected: _selectedCategory == 'SNACKS',
                                onTap: () => _filterByCategory('SNACKS'),
                              ),
                              _CategoryChip(
                                label: 'Fruits',
                                isSelected: _selectedCategory == 'FRUITS',
                                onTap: () => _filterByCategory('FRUITS'),
                              ),
                              _CategoryChip(
                                label: 'Dairy',
                                isSelected: _selectedCategory == 'DAIRY',
                                onTap: () => _filterByCategory('DAIRY'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Food List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredFoods.length,
                    itemBuilder: (context, index) {
                      final food = _filteredFoods[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          title: Text(food.name),
                          subtitle: Text(
                            '${food.calories} cal • ${food.proteinG.toStringAsFixed(1)}g protein',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.green),
                            onPressed: () => _addFoodToLog(food),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Color _getMealTypeColor(String mealType) {
    switch (mealType) {
      case 'BREAKFAST':
        return Colors.orange;
      case 'LUNCH':
        return Colors.green;
      case 'DINNER':
        return Colors.blue;
      case 'SNACK':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getMealTypeIcon(String mealType) {
    switch (mealType) {
      case 'BREAKFAST':
        return Icons.free_breakfast;
      case 'LUNCH':
        return Icons.lunch_dining;
      case 'DINNER':
        return Icons.dinner_dining;
      case 'SNACK':
        return Icons.fastfood;
      default:
        return Icons.restaurant;
    }
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: ThemeConfig.primaryColor.withOpacity(0.2),
        checkmarkColor: ThemeConfig.primaryColor,
      ),
    );
  }
}

class _AddFoodDialog extends StatefulWidget {
  final FoodItem food;

  const _AddFoodDialog({required this.food});

  @override
  State<_AddFoodDialog> createState() => _AddFoodDialogState();
}

class _AddFoodDialogState extends State<_AddFoodDialog> {
  late double _quantity;
  String _mealType = 'SNACK';
  late int _calculatedCalories;
  int _pieces = 1;

  @override
  void initState() {
    super.initState();
    _quantity = widget.food.servingSizeG;
    _calculateNutrition();
  }

  void _calculateNutrition() {
    final multiplier = _quantity / widget.food.servingSizeG;
    setState(() {
      _calculatedCalories = (widget.food.calories * multiplier).round();
    });
  }

  void _updateFromPieces() {
    setState(() {
      _quantity = widget.food.servingSizeG * _pieces;
      _calculateNutrition();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add ${widget.food.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Number of pieces/servings:'),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _pieces > 1 ? () {
                  setState(() {
                    _pieces--;
                    _updateFromPieces();
                  });
                } : null,
              ),
              Text(
                '$_pieces',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () {
                  setState(() {
                    _pieces++;
                    _updateFromPieces();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Or adjust quantity (grams):'),
          Slider(
            value: _quantity,
            min: 10,
            max: widget.food.servingSizeG * 10,
            divisions: 100,
            label: _quantity.toStringAsFixed(0),
            onChanged: (value) {
              setState(() {
                _quantity = value;
                _pieces = (_quantity / widget.food.servingSizeG).round();
                if (_pieces < 1) _pieces = 1;
                _calculateNutrition();
              });
            },
          ),
          Text(
            '${_quantity.toStringAsFixed(0)}g = $_calculatedCalories cal',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Text('Meal Type:'),
          DropdownButton<String>(
            value: _mealType,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'BREAKFAST', child: Text('Breakfast')),
              DropdownMenuItem(value: 'LUNCH', child: Text('Lunch')),
              DropdownMenuItem(value: 'DINNER', child: Text('Dinner')),
              DropdownMenuItem(value: 'SNACK', child: Text('Snack')),
              DropdownMenuItem(value: 'MORNING_SNACK', child: Text('Morning Snack')),
              DropdownMenuItem(value: 'EVENING_SNACK', child: Text('Evening Snack')),
            ],
            onChanged: (value) {
              setState(() {
                _mealType = value!;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'quantity': _quantity,
              'mealType': _mealType,
            });
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

// History view widget methods
extension on _FoodLoggingScreenState {
  Widget _buildHistoryView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Food Log History',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Last 7 days of your food intake',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          
          if (_weekHistory.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No food log history yet',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _weekHistory.length,
              itemBuilder: (context, index) {
                final dayLog = _weekHistory[index];
                final date = DateTime.parse(dayLog['date']);
                final isToday = date.year == DateTime.now().year &&
                    date.month == DateTime.now().month &&
                    date.day == DateTime.now().day;
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDate(date),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (isToday)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ThemeConfig.primaryColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'Today',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${dayLog['total_calories']} cal',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: ThemeConfig.secondaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${dayLog['food_count']} items',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildNutrientChip(
                              'Protein',
                              '${dayLog['total_protein_g'].toStringAsFixed(0)}g',
                              Colors.orange,
                            ),
                            const SizedBox(width: 8),
                            _buildNutrientChip(
                              'Carbs',
                              '${dayLog['total_carbs_g'].toStringAsFixed(0)}g',
                              Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            _buildNutrientChip(
                              'Fats',
                              '${dayLog['total_fats_g'].toStringAsFixed(0)}g',
                              Colors.purple,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildNutrientChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'Today';
    } else if (date.year == yesterday.year && 
               date.month == yesterday.month && 
               date.day == yesterday.day) {
      return 'Yesterday';
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                     'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }
}

class _AddCustomFoodDialog extends StatefulWidget {
  const _AddCustomFoodDialog();

  @override
  State<_AddCustomFoodDialog> createState() => _AddCustomFoodDialogState();
}

class _AddCustomFoodDialogState extends State<_AddCustomFoodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _foodNameController = TextEditingController();
  final _servingSizeController = TextEditingController(text: '100');
  final _caloriesPerServingController = TextEditingController();
  final _quantityController = TextEditingController(text: '100');
  String _mealType = 'SNACK';
  int _calculatedCalories = 0;

  @override
  void dispose() {
    _foodNameController.dispose();
    _servingSizeController.dispose();
    _caloriesPerServingController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _calculateCalories() {
    final servingSize = double.tryParse(_servingSizeController.text) ?? 0;
    final caloriesPerServing = int.tryParse(_caloriesPerServingController.text) ?? 0;
    final quantity = double.tryParse(_quantityController.text) ?? 0;

    if (servingSize > 0 && caloriesPerServing > 0 && quantity > 0) {
      setState(() {
        _calculatedCalories = ((caloriesPerServing * quantity) / servingSize).round();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Custom Food'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter food details from package label:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              
              // Food Name
              TextFormField(
                controller: _foodNameController,
                decoration: const InputDecoration(
                  labelText: 'Food Name *',
                  hintText: 'e.g., Maggie Noodles, White Bread',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter food name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Serving Size
              TextFormField(
                controller: _servingSizeController,
                decoration: const InputDecoration(
                  labelText: 'Serving Size (grams) *',
                  hintText: 'e.g., 100',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (_) => _calculateCalories(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter serving size';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Calories Per Serving
              TextFormField(
                controller: _caloriesPerServingController,
                decoration: const InputDecoration(
                  labelText: 'Calories per Serving *',
                  hintText: 'e.g., 350',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (_) => _calculateCalories(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter calories';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Text(
                'How much did you eat?',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),

              // Quantity Eaten
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity Eaten (grams) *',
                  hintText: 'e.g., 150',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (_) => _calculateCalories(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quantity';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Calculated Calories Display
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ThemeConfig.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Calories:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '$_calculatedCalories cal',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ThemeConfig.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Meal Type
              const Text('Meal Type:'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _mealType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'BREAKFAST', child: Text('Breakfast')),
                  DropdownMenuItem(value: 'LUNCH', child: Text('Lunch')),
                  DropdownMenuItem(value: 'DINNER', child: Text('Dinner')),
                  DropdownMenuItem(value: 'SNACK', child: Text('Snack')),
                  DropdownMenuItem(value: 'MORNING_SNACK', child: Text('Morning Snack')),
                  DropdownMenuItem(value: 'EVENING_SNACK', child: Text('Evening Snack')),
                ],
                onChanged: (value) {
                  setState(() {
                    _mealType = value!;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              if (_calculatedCalories == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill all fields to calculate calories'),
                  ),
                );
                return;
              }

              // Create a custom food item in the backend
              final customFoodData = {
                'name': _foodNameController.text,
                'serving_size_g': double.parse(_servingSizeController.text),
                'calories': int.parse(_caloriesPerServingController.text),
                'quantity': double.parse(_quantityController.text),
              };

              Navigator.pop(context, {
                'food_name': _foodNameController.text,
                'food_item_id': -1, // Will be created on backend
                'quantity': double.parse(_quantityController.text),
                'mealType': _mealType,
                'calories': _calculatedCalories,
                'custom_food_data': customFoodData,
              });
            }
          },
          child: const Text('Add to Log'),
        ),
      ],
    );
  }
}
