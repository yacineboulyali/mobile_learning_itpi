import 'package:flutter/material.dart';
import 'dart:io';
import '../models/question_model.dart';
import '../models/answer_model.dart';
import '../models/comment_model.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';

class QuestionDetailScreen extends StatefulWidget {
  final Question question;

  const QuestionDetailScreen({super.key, required this.question});

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  final _answerController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;
  List<Answer> _answers = [];
  bool _isLoadingAnswers = true;
  List<Comment> _comments = [];
  bool _isLoadingComments = true;

  // Local state to track liked answers in this session. IDs are now Ints.
  final Set<int> _likedAnswerIds = {};

  @override
  void initState() {
    super.initState();
    _loadAnswers();
    _loadComments();
  }

  Future<void> _loadAnswers() async {
    final answers = await DatabaseService().getAnswers(widget.question.id);
    if (mounted) {
      setState(() {
        _answers = answers;
        _isLoadingAnswers = false;
      });
    }
  }

  Future<void> _loadComments() async {
    final comments = await DatabaseService().getComments(
      'question',
      widget.question.id,
    );
    if (mounted) {
      setState(() {
        _comments = comments;
        _isLoadingComments = false;
      });
    }
  }

  Future<void> _addComment(String content) async {
    if (content.isEmpty) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final currentUser = AuthService().currentUserSync;
    if (currentUser == null) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text("Connectez-vous pour commenter.")),
      );
      return;
    }

    // Optimistic update
    final tempComment = Comment(
      id: "-1",
      content: content,
      datePublication: DateTime.now(),
      userId: currentUser.id,
      questionId: widget.question.id.toString(),
      author: currentUser,
    );

    setState(() {
      _comments.add(tempComment);
    });

    final success = await DatabaseService().addComment(
      content,
      'question',
      widget.question.id,
      currentUser.id,
    );

    if (!success) {
      if (mounted) {
        setState(() {
          _comments.remove(tempComment);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erreur lors de l'ajout du commentaire."),
          ),
        );
      }
    } else {
      // Ideally refresh to get real ID, but for now ok
    }
  }

  void _showAddCommentDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Ajouter un commentaire"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Votre commentaire..."),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addComment(controller.text.trim());
            },
            child: const Text("Envoyer"),
          ),
        ],
      ),
    );
  }

  void _editQuestion() {
    final titleController = TextEditingController(text: widget.question.title);
    final descController = TextEditingController(
      text: widget.question.description,
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Modifier la question"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Titre",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final description = descController.text.trim();

              if (title.isEmpty || description.isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text("Veuillez remplir tous les champs"),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext);

              final currentUser = AuthService().currentUser;
              if (currentUser == null) return;

              final success = await DatabaseService().updateQuestion(
                widget.question.id,
                currentUser.id,
                title,
                description,
              );

              if (!mounted) return;
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);

              if (success) {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Question modifiée avec succès"),
                  ),
                );
                // Go back to refresh the list
                navigator.pop(true);
              } else {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Erreur lors de la modification"),
                  ),
                );
              }
            },
            child: const Text("Modifier"),
          ),
        ],
      ),
    );
  }

  void _deleteQuestion() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer la question"),
        content: const Text(
          "Êtes-vous sûr de vouloir supprimer cette question ? Cette action est irréversible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(dialogContext);

              final currentUser = AuthService().currentUser;
              if (currentUser == null) return;

              final success = await DatabaseService().deleteQuestion(
                widget.question.id,
                currentUser.id,
              );

              if (!mounted) return;
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);

              if (success) {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Question supprimée avec succès"),
                  ),
                );
                // Go back to previous screen
                navigator.pop(true); // true indicates deletion
              } else {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Erreur lors de la suppression"),
                  ),
                );
              }
            },
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  void _editAnswer(Answer answer) {
    final contentController = TextEditingController(text: answer.content);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Modifier la réponse"),
        content: TextField(
          controller: contentController,
          decoration: const InputDecoration(
            labelText: "Contenu",
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              final content = contentController.text.trim();

              if (content.isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text("Le contenu ne peut pas être vide"),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext);

              final currentUser = AuthService().currentUser;
              if (currentUser == null) return;

              final success = await DatabaseService().updateAnswer(
                answer.id,
                currentUser.id,
                content,
              );

              if (!mounted) return;
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              if (success) {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(content: Text("Réponse modifiée avec succès")),
                );
                // Reload answers
                _loadAnswers();
              } else {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Erreur lors de la modification"),
                  ),
                );
              }
            },
            child: const Text("Modifier"),
          ),
        ],
      ),
    );
  }

  void _deleteAnswer(Answer answer) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Supprimer la réponse"),
        content: const Text(
          "Êtes-vous sûr de vouloir supprimer cette réponse ? Cette action est irréversible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(dialogContext);

              final currentUser = AuthService().currentUser;
              if (currentUser == null) return;

              // Optimistic update: remove from list immediately
              setState(() {
                _answers.removeWhere((a) => a.id == answer.id);
              });

              final success = await DatabaseService().deleteAnswer(
                answer.id,
                currentUser.id,
              );

              if (!mounted) return;
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              if (success) {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Réponse supprimée avec succès"),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
              } else {
                // Revert if failed
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Erreur lors de la suppression"),
                    backgroundColor: Colors.red,
                  ),
                );
                _loadAnswers(); // Reload to restore
              }
            },
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  Future<void> _markAnswerAsCorrect(Answer answer) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final currentUser = AuthService().currentUser;
    if (currentUser == null) return;

    // Check if user is professor or question author
    final isProfessor =
        currentUser.role == 'ENSEIGNANT' || currentUser.role == 'PROF';
    final isQuestionAuthor = widget.question.userId == currentUser.id;

    if (!isProfessor && !isQuestionAuthor) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Seuls les professeurs et l\'auteur peuvent marquer une réponse comme correcte',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newValidationState = !answer.isValidated;

    final success = await DatabaseService().markAnswerAsCorrect(
      answer.id,
      widget.question.id,
      currentUser.id,
      newValidationState,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newValidationState
                ? 'Réponse marquée comme correcte !'
                : 'Validation retirée',
          ),
          backgroundColor: AppTheme.successGreen,
        ),
      );
      _loadAnswers(); // Reload answers to show updated state
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la validation'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _answerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).iconTheme.color,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Détail de la question",
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        elevation: 1,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      _buildHeader(),
                      const SizedBox(height: 16),

                      // Question Content
                      Text(
                        widget.question.title ?? 'Sans titre',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.question.description,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Comments Section
                      if (_isLoadingComments)
                        const SizedBox(
                          height: 20,
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_comments.isNotEmpty)
                              ..._comments.map(
                                (comment) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 8.0,
                                    left: 8.0,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${comment.author?.name ?? 'Anonyme'}: ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          comment.content,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            // Add Comment Button
                            TextButton.icon(
                              onPressed: () {
                                _showAddCommentDialog(context);
                              },
                              icon: const Icon(Icons.comment, size: 14),
                              label: const Text(
                                "Ajouter un commentaire",
                                style: TextStyle(fontSize: 12),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                alignment: Alignment.centerLeft,
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 24),
                      Container(
                        height: 1,
                        color: Theme.of(context).dividerColor,
                      ),
                      const SizedBox(height: 20),

                      // Answers Section
                      Text(
                        "RÉPONSES",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).hintColor,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_isLoadingAnswers)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_answers.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(
                            child: Text(
                              "Aucune réponse pour le moment. Soyez le premier !",
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _answers.length,
                          itemBuilder: (context, index) {
                            return _buildAnswerItem(_answers[index]);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom Input
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final currentUser = AuthService().currentUser;
    final isOwner = currentUser?.id == widget.question.userId;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.blue.shade100,
          backgroundImage:
              (widget.question.author?.avatarUrl != null &&
                  widget.question.author!.avatarUrl!.isNotEmpty)
              ? (widget.question.author!.avatarUrl!.startsWith('http') ||
                        widget.question.author!.avatarUrl!.startsWith('https')
                    ? NetworkImage(widget.question.author!.avatarUrl!)
                    : FileImage(File(widget.question.author!.avatarUrl!))
                          as ImageProvider)
              : null,
          child:
              (widget.question.author?.avatarUrl == null ||
                  widget.question.author!.avatarUrl!.isEmpty)
              ? Text(
                  widget.question.author!.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                    fontSize: 16,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.question.author?.name ?? 'Anonyme',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.question.author?.role ?? 'ETUDIANT',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textGray,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                widget.question.timeAgo,
                style: const TextStyle(fontSize: 12, color: AppTheme.textGray),
              ),
            ],
          ),
        ),
        if (isOwner)
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: Theme.of(context).iconTheme.color,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                _editQuestion();
              } else if (value == 'delete') {
                _deleteQuestion();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('Modifier'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Supprimer', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildAnswerItem(Answer answer) {
    final isLiked = _likedAnswerIds.contains(answer.id);
    // Calculate display count (mock logic: base + 1 if liked by us)
    final displayUsefulCount = answer.usefulCount + (isLiked ? 1 : 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: answer.isValidated
              ? AppTheme.successGreen
              : Theme.of(context).dividerColor,
          width: answer.isValidated ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.blue.shade100,
                backgroundImage:
                    (answer.author?.avatarUrl != null &&
                        answer.author!.avatarUrl!.isNotEmpty)
                    ? (answer.author!.avatarUrl!.startsWith('http') ||
                              answer.author!.avatarUrl!.startsWith('https')
                          ? NetworkImage(answer.author!.avatarUrl!)
                          : FileImage(File(answer.author!.avatarUrl!))
                                as ImageProvider)
                    : null,
                child:
                    (answer.author?.avatarUrl == null ||
                        answer.author!.avatarUrl!.isEmpty)
                    ? Text(
                        answer.author!.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                          fontSize: 14,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  answer.author?.name ?? 'Anonyme',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (answer.isValidated)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    // ignore: deprecated_member_use
                    color: AppTheme.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.check, size: 14, color: AppTheme.successGreen),
                      SizedBox(width: 4),
                      Text(
                        "Validé",
                        style: TextStyle(
                          color: AppTheme.successGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              // Add menu for answer owner
              if (AuthService().currentUser?.id == answer.userId)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 20,
                    color: Theme.of(context).iconTheme.color,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editAnswer(answer);
                    } else if (value == 'delete') {
                      _deleteAnswer(answer);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Supprimer',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              // Add validation button for professors and question author
              if (AuthService().currentUser?.role == 'ENSEIGNANT' ||
                  AuthService().currentUser?.role == 'PROF' ||
                  widget.question.userId == AuthService().currentUser?.id)
                IconButton(
                  icon: Icon(
                    answer.isValidated
                        ? Icons.check_circle
                        : Icons.check_circle_outline,
                    color: answer.isValidated
                        ? AppTheme.successGreen
                        : Colors.grey,
                    size: 22,
                  ),
                  onPressed: () => _markAnswerAsCorrect(answer),
                  tooltip: answer.isValidated
                      ? 'Retirer la validation'
                      : 'Marquer comme correcte',
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 40, top: 4),
            child: Text(
              answer.timeAgo,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            answer.content,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 12),
          // Actions Row (Like)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    if (isLiked) {
                      _likedAnswerIds.remove(answer.id);
                    } else {
                      _likedAnswerIds.add(answer.id);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Icon(
                        isLiked
                            ? Icons.thumb_up_alt
                            : Icons.thumb_up_alt_outlined,
                        size: 18,
                        color: isLiked ? AppTheme.primaryBlue : Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "$displayUsefulCount",
                        style: TextStyle(
                          color: isLiked ? AppTheme.primaryBlue : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: TextField(
                controller: _answerController,
                maxLines: null,
                textInputAction: TextInputAction.send,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
                decoration: const InputDecoration(
                  hintText: "Écrire une réponse...",
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                onSubmitted: (_) => _sendAnswer(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: _isSending ? null : _sendAnswer,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppTheme.primaryBlue,
                shape: BoxShape.circle,
              ),
              child: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendAnswer() async {
    final text = _answerController.text.trim();
    if (text.isEmpty) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    // Use currentUserSync for immediate UI access if cached, or async.
    // For now we'll just check if currentUserId is present or use the mock getter
    final currentUser = AuthService().currentUserSync;
    final userId = AuthService().currentUserId;

    if (currentUser == null || userId == null) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text("Connectez-vous pour répondre.")),
      );
      return;
    }

    // 1. Optimistic Update: Add to local list immediately
    final optimisticAnswer = Answer(
      id: -1 * DateTime.now().millisecondsSinceEpoch, // Temp negative ID
      author: currentUser,
      content: text,
      datePublication: DateTime.now(), // Use DateTime now
      questionId: widget.question.id,
      userId: userId,
      isValidated: false,
      usefulCount: 0,
    );

    setState(() {
      _answers.add(optimisticAnswer);
      _isSending = true;
    });

    _answerController.clear();

    // Scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // 2. Perform actual API call
    try {
      final success = await DatabaseService().addAnswer(
        text,
        widget.question.id,
        userId,
      );

      if (!success) {
        // Rollback if failed
        if (mounted) {
          setState(() {
            _answers.remove(optimisticAnswer);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Échec de l'envoi de la réponse.")),
          );
        }
      } else {
        // Refresh to get real ID? For now fine.
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _answers.remove(optimisticAnswer);
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }
}
