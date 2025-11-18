import 'package:flutter/material.dart';
import 'dart:async'; // Nécessaire pour simuler l'appel API (Future.delayed)
import 'dart:convert'; // Nécessaire pour manipuler JSON (si l'API était réelle)

// --- Modèle de Données ---

class Task {
  final String id;
  String title;
  bool isCompleted;

  Task({required this.id, required this.title, this.isCompleted = false});
}

// --- Thème de l'Application ---

// Couleurs harmonieuses: Bleu profond, vert-menthe pour l'accentuation
const Color primaryColor = Color(0xFF1E88E5); // Bleu Lumineux (comme Google)
const Color accentColor = Color(0xFF4DB6AC); // Vert Menthe Apaisant
const Color backgroundColor = Color(0xFFF5F5F5); // Fond très clair
const Color cardColor = Colors.white;

// --- Application Principale ---

void main() {
  runApp(const GeminiTodoApp());
}

class GeminiTodoApp extends StatelessWidget {
  const GeminiTodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liste de Tâches Gemini',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          color: primaryColor,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: cardColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: accentColor,
        ),
        colorScheme: ColorScheme.fromSwatch().copyWith(secondary: accentColor),
        useMaterial3: true,
      ),
      home: const TodoScreen(),
    );
  }
}

// --- Écran de la Liste de Tâches ---

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final List<Task> _tasks = [];
  final TextEditingController _taskController = TextEditingController();
  String? _geminiSuggestion;
  bool _isLoadingSuggestions = false;

  @override
  void initState() {
    super.initState();
    // Tâches initiales
    _tasks.add(Task(id: '1', title: 'Planifier la structure de l\'application mobile', isCompleted: true));
    _tasks.add(Task(id: '2', title: 'Implémenter le service Gemini API', isCompleted: false));
    _tasks.add(Task(id: '3', title: 'Acheter des légumes pour le dîner'));
  }

  // --- Logique de Gestion des Tâches ---

  void _addTask(String title) {
    if (title.trim().isNotEmpty) {
      setState(() {
        _tasks.insert(0, Task(id: DateTime.now().toString(), title: title.trim()));
      });
      _taskController.clear();
      FocusScope.of(context).unfocus(); // Ferme le clavier
    }
  }

  void _toggleTask(Task task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
      // Optionnel: déplacer la tâche en bas de liste si complétée
      if (task.isCompleted) {
        _tasks.removeWhere((t) => t.id == task.id);
        _tasks.add(task);
      } else {
        // La déplacer en haut si dé-complétée
        _tasks.removeWhere((t) => t.id == task.id);
        _tasks.insert(0, task);
      }
    });
  }

  void _deleteTask(Task task) {
    setState(() {
      _tasks.removeWhere((t) => t.id == task.id);
    });
  }

  // --- Logique d'Appel à l'API Gemini (Simulée) ---

  Future<void> _getSuggestions() async {
    setState(() {
      _isLoadingSuggestions = true;
      _geminiSuggestion = null;
    });

    final pendingTasks = _tasks.where((t) => !t.isCompleted).map((t) => t.title).toList();
    
    // Si aucune tâche, demander une tâche de démarrage
    if (pendingTasks.isEmpty) {
      pendingTasks.add("Rien à faire, proposer une tâche productive.");
    }
    
    final userQuery =
        "Agis comme un assistant de productivité. En te basant sur cette liste de tâches en attente: ${pendingTasks.join(', ')}. Propose une seule suggestion actionnable, originale et utile pour améliorer la productivité ou pour compléter ces tâches. Réponds de manière amicale en une seule phrase courte et directe.";

    // --- DÉBUT SIMULATION API ---
    // NOTE: Dans une application réelle, vous utiliseriez le package 'http' et une clé API
    // (Décommentez le code ci-dessous et ajoutez le package 'http' dans pubspec.yaml)
    /*
    const apiKey = ""; // Remplacer par la clé API
    const apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-09-2025:generateContent';

    // Construire le corps de la requête
    final payload = {
      "contents": [{"parts": [{"text": userQuery}]}],
      "systemInstruction": {"parts": [{"text": "You are a friendly productivity assistant."}]},
      "tools": [{"google_search": {}}], // Pour un grounding si nécessaire
    };

    try {
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final suggestionText = data['candidates'][0]['content']['parts'][0]['text'];
        _geminiSuggestion = suggestionText;
      } else {
        _geminiSuggestion = "Erreur de l'API: ${response.statusCode}";
      }
    } catch (e) {
      _geminiSuggestion = "Erreur de connexion: $e";
    }
    */

    // SIMULATION (Retarder pour montrer l'indicateur de chargement)
    await Future.delayed(const Duration(seconds: 2));

    if (pendingTasks.length > 2) {
      _geminiSuggestion = "Il est temps de regrouper les petites tâches. Créez un 'lot de tâches' pour gagner du temps !";
    } else if (pendingTasks.length == 1 && pendingTasks[0] != "Rien à faire, proposer une tâche productive.") {
      _geminiSuggestion = "Focus total ! Concentrez-vous uniquement sur cette tâche pour la terminer rapidement.";
    } else {
      _geminiSuggestion = "Votre liste est vide, félicitations ! Ajoutez une tâche pour apprendre une nouvelle compétence aujourd'hui.";
    }
    // --- FIN SIMULATION API ---

    setState(() {
      _isLoadingSuggestions = false;
    });
  }
  
  // --- Widgets UI ---

  Widget _buildTaskInput() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _taskController,
                  decoration: const InputDecoration(
                    hintText: 'Ajouter une nouvelle tâche...',
                    border: InputBorder.none,
                  ),
                  onSubmitted: _addTask,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: primaryColor, size: 30),
                onPressed: () => _addTask(_taskController.text),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskItem(Task task) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: task.isCompleted ? const BorderSide(color: accentColor, width: 2) : BorderSide.none,
      ),
      child: ListTile(
        onTap: () => _toggleTask(task),
        leading: Icon(
          task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: task.isCompleted ? accentColor : primaryColor.withOpacity(0.7),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
            color: task.isCompleted ? Colors.grey : Colors.black87,
            fontWeight: task.isCompleted ? FontWeight.normal : FontWeight.w500,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () => _deleteTask(task),
        ),
      ),
    );
  }

  Widget _buildGeminiPanel() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: primaryColor,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology_alt, color: cardColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Suggestion Gemini',
                  style: TextStyle(
                    color: cardColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _getSuggestions,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _isLoadingSuggestions
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: cardColor,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.refresh, color: cardColor, size: 18),
                  ),
                ),
              ],
            ),
            const Divider(color: cardColor, height: 20),
            if (_geminiSuggestion != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  _geminiSuggestion!,
                  style: const TextStyle(
                    color: cardColor,
                    fontStyle: FontStyle.italic,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              )
            else if (!_isLoadingSuggestions)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                  "Appuyez sur l'icône de rafraîchissement pour obtenir une astuce de productivité personnalisée basée sur vos tâches !",
                  style: TextStyle(
                    color: cardColor,
                    fontStyle: FontStyle.italic,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- Construction de l'Écran ---

  @override
  Widget build(BuildContext context) {
    final pendingTasks = _tasks.where((t) => !t.isCompleted).toList();
    final completedTasks = _tasks.where((t) => t.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gemini To-Do List'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildTaskInput(),
          _buildGeminiPanel(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80), // Pour l'espace au bas
              children: [
                if (pendingTasks.isNotEmpty)
                  _buildSectionHeader(context, 'À Faire (${pendingTasks.length})', primaryColor),
                ...pendingTasks.map(_buildTaskItem),
                
                if (completedTasks.isNotEmpty)
                  _buildSectionHeader(context, 'Terminé (${completedTasks.length})', accentColor),
                ...completedTasks.map(_buildTaskItem),
              ],
            ),
          ),
        ],
      ),
      // Floating Action Button pour ajouter des tâches (alternative à l'entrée)
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskModal(context),
        child: const Icon(Icons.add, color: cardColor),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  void _showAddTaskModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext bc) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bc).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'Ajouter une Tâche Rapide',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _taskController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nom de la tâche',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: accentColor, width: 2),
                  ),
                ),
                onSubmitted: (value) {
                  _addTask(value);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  _addTask(_taskController.text);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.check, color: cardColor),
                label: const Text('Ajouter', style: TextStyle(color: cardColor)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}