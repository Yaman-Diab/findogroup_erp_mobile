import 'package:equatable/equatable.dart';

final class Abilities extends Equatable {
  const Abilities({
    this.edit = false,
    this.delete = false,
    this.approve = false,
    this.comment = false,
    this.transitions = const [],
  });

  final bool edit;
  final bool delete;
  final bool approve;
  final bool comment;
  final List<int> transitions;

  @override
  List<Object?> get props => [edit, delete, approve, comment, transitions];
}
