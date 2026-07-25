import 'package:equatable/equatable.dart';

class FaqItem extends Equatable {
  const FaqItem({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final String category;

  @override
  List<Object?> get props => <Object?>[
        question,
        answer,
        category,
      ];
}
