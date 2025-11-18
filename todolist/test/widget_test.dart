import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Importez le fichier principal de l'application
import '../main.dart'; // Assurez-vous que le chemin est correct

void main() {
  // Test 1: Vérifie le rendu du titre et du panneau Gemini
  testWidgets('L\'application démarre et affiche les composants principaux', (WidgetTester tester) async {
    // Construire l'application et déclencher un rendu
    await tester.pumpWidget(const GeminiTodoApp());

    // Vérifier que le titre de l'AppBar est présent
    expect(find.text('Gemini To-Do List'), findsOneWidget);

    // Vérifier que le panneau de suggestion Gemini est présent
    expect(find.text('Suggestion Gemini'), findsOneWidget);

    // Vérifier que le champ de saisie de tâche est présent
    expect(find.text('Ajouter une nouvelle tâche...'), findsOneWidget);

    // Vérifier que les tâches initiales sont présentes
    expect(find.text('Acheter des légumes pour le dîner'), findsOneWidget);
  });

  // Test 2: Vérifie l'ajout d'une nouvelle tâche via le champ de texte
  testWidgets('Ajouter une nouvelle tâche et la voir apparaître dans la liste', (WidgetTester tester) async {
    await tester.pumpWidget(const GeminiTodoApp());

    const String newTaskTitle = 'Faire la révision du code';

    // 1. Entrer du texte dans le champ de saisie
    await tester.enterText(find.byType(TextField).first, newTaskTitle);

    // 2. Appuyer sur le bouton d'ajout (l'icône +)
    await tester.tap(find.byIcon(Icons.add_circle));

    // 3. Déclencher un rendu pour que l'état de l'interface utilisateur se mette à jour
    await tester.pump();

    // 4. Vérifier que la nouvelle tâche est affichée dans la liste
    expect(find.text(newTaskTitle), findsOneWidget);

    // 5. Vérifier que le champ de saisie est à nouveau vide
    expect(find.text('Ajouter une nouvelle tâche...'), findsOneWidget); // Laisser le hint text
    expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, isEmpty);
  });

  // Test 3: Vérifie le basculement (toggle) d'une tâche
  testWidgets('Basculer une tâche la marque comme terminée et la déplace', (WidgetTester tester) async {
    await tester.pumpWidget(const GeminiTodoApp());

    const String taskToToggle = 'Implémenter le service Gemini API';

    // 1. Vérifier que la tâche est dans la section "À Faire" (avant le basculement)
    // Nous ne pouvons pas vérifier la section directement, mais nous pouvons compter les "check_circle" (terminé)
    Finder pendingTaskIcon = find.widgetWithIcon(ListTile, Icons.radio_button_unchecked).at(0);
    expect(find.text(taskToToggle), findsOneWidget);

    // 2. Basculer la tâche en appuyant sur son ListTile
    await tester.tap(find.widgetWithText(ListTile, taskToToggle));

    // 3. Déclencher un rendu pour mettre à jour l'interface utilisateur
    await tester.pump();

    // 4. Vérifier que l'icône de la tâche est maintenant le cercle coché (check_circle)
    expect(find.widgetWithIcon(ListTile, Icons.check_circle), findsNWidgets(2)); // Une tâche était déjà terminée (initiale)

    // 5. Basculer à nouveau la tâche
    await tester.tap(find.widgetWithText(ListTile, taskToToggle));
    await tester.pump();

    // 6. Vérifier que l'icône de la tâche est redevenu le cercle non coché
    expect(find.widgetWithIcon(ListTile, Icons.check_circle), findsOneWidget); // Retour à la tâche initialement complétée
  });
}