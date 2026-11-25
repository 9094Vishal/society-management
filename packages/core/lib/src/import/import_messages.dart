import '../../l10n/gen/app_localizations.dart';
import 'unit_import.dart';

/// Import problems in the reader's language.
extension ImportMessages on AppLocalizations {
  String importFieldName(ImportField field) => switch (field) {
        ImportField.file => fieldFile,
        ImportField.block => fieldBlock,
        ImportField.number => fieldNumber,
        ImportField.floor => fieldFloor,
        ImportField.carpetArea => fieldArea,
        ImportField.unitType => fieldType,
        ImportField.ownerName => fieldOwnerName,
        ImportField.ownerPhone => fieldOwnerPhone,
        ImportField.tenantName => fieldTenantName,
        ImportField.tenantPhone => fieldTenantPhone,
        ImportField.openingBalance => fieldBalance,
      };

  String importIssueMessage(ImportIssue issue) => switch (issue.code) {
        ImportIssueCode.notExcel => issueNotExcel,
        ImportIssueCode.noHeader => issueNoHeader,
        ImportIssueCode.empty => issueEmpty,
        ImportIssueCode.tooManyRows => issueTooMany,
        ImportIssueCode.missingNumber => issueMissingNumber,
        ImportIssueCode.duplicateFlat => issueDuplicate(issue.value ?? '', issue.other ?? 0),
        ImportIssueCode.invalidPhone => issueInvalidPhone(issue.value ?? ''),
        ImportIssueCode.invalidNumber => issueInvalidNumber(issue.value ?? ''),
        ImportIssueCode.invalidAmount => issueInvalidAmount(issue.value ?? ''),
        ImportIssueCode.samePhoneTwice => issueSamePhone,
        ImportIssueCode.nameWithoutPhone => issueNameWithoutPhone,
      };
}
