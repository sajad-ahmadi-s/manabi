enum AccountRole { organizer, student }

extension AccountRolePermissions on AccountRole {
  bool get canManageExams => this == AccountRole.organizer;
  bool get canMarkAnswers => this == AccountRole.organizer;
  bool get canManageSubscription => this == AccountRole.organizer;
}
