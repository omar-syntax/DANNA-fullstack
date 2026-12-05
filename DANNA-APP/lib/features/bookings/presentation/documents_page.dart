// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/booking.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_fields.dart';
import '../../../core/widgets/async_states.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'bookings_providers.dart';

/// Documents attached to one booking request.
class DocumentsPage extends ConsumerStatefulWidget {
  const DocumentsPage({super.key, required this.bookingId});

  final int bookingId;

  @override
  ConsumerState<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends ConsumerState<DocumentsPage> {
  static const int _maxFileBytes = 10 * 1024 * 1024;

  final TextEditingController _typeController = TextEditingController();
  bool _uploading = false;
  int? _downloadingId;

  @override
  void dispose() {
    _typeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context);
    final documentType = _typeController.text.trim();
    if (documentType.isEmpty) {
      _showMessage(l10n.errorValidation);
      return;
    }

    List<PlatformFile> files;
    try {
      files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const <String>['pdf', 'jpg', 'jpeg', 'png'],
      );
    } on Object {
      _showMessage(l10n.errorGeneric);
      return;
    }
    if (files.isEmpty) return;

    final file = files.single;
    final path = file.path;
    if (path == null || path.isEmpty) {
      _showMessage(l10n.errorGeneric);
      return;
    }
    final fileSize = await file.length();
    if (fileSize != null && fileSize > _maxFileBytes) {
      _showMessage(l10n.bookingUploadHint);
      return;
    }

    setState(() => _uploading = true);
    try {
      await ref
          .read(bookingsRepositoryProvider)
          .uploadDocument(
            widget.bookingId,
            filePath: path,
            documentType: documentType,
          );
      if (!mounted) return;
      ref.invalidate(bookingDetailProvider(widget.bookingId));
      _typeController.clear();
      _showMessage(l10n.success);
    } on ApiFailure catch (failure) {
      _showMessage(bookingErrorMessage(failure, l10n));
    } on Object catch (error) {
      _showMessage(bookingErrorMessage(error, l10n));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _download(BookingDocument document) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _downloadingId = document.id);
    try {
      final link = await ref
          .read(bookingsRepositoryProvider)
          .downloadUrl(widget.bookingId, document.id);
      final uri = Uri.tryParse(link.url);
      if (uri == null) {
        _showMessage(l10n.errorGeneric);
        return;
      }
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) _showMessage(l10n.errorGeneric);
    } on ApiFailure catch (failure) {
      _showMessage(bookingErrorMessage(failure, l10n));
    } on Object catch (error) {
      _showMessage(bookingErrorMessage(error, l10n));
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detail = ref.watch(bookingDetailProvider(widget.bookingId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingDocuments)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.bookingUploadHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: AppTextField(
                label: l10n.bookingDocumentType,
                controller: _typeController,
                prefixIcon: Icons.label_outline,
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: PrimaryButton(
                label: l10n.bookingUploadDocument,
                icon: Icons.upload_file_outlined,
                width: double.infinity,
                loading: _uploading,
                onPressed: _upload,
              ),
            ),
            Expanded(
              child: detail.when(
                loading: () => LoadingView(message: l10n.loading),
                error: (error, _) => ErrorView(
                  message: bookingErrorMessage(error, l10n),
                  retryLabel: l10n.retry,
                  onRetry: () =>
                      ref.invalidate(bookingDetailProvider(widget.bookingId)),
                ),
                data: (booking) => _DocumentList(
                  documents: booking.documents,
                  downloadingId: _downloadingId,
                  l10n: l10n,
                  onDownload: _download,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentList extends StatelessWidget {
  const _DocumentList({
    required this.documents,
    required this.downloadingId,
    required this.l10n,
    required this.onDownload,
  });

  final List<BookingDocument> documents;
  final int? downloadingId;
  final AppLocalizations l10n;
  final Future<void> Function(BookingDocument document) onDownload;

  @override
  Widget build(BuildContext context) {
    if (documents.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          EmptyView(
            icon: Icons.description_outlined,
            title: l10n.bookingNoDocuments,
            message: l10n.bookingUploadHint,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      itemCount: documents.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) =>
          _buildDocumentTile(document: documents[index], l10n: l10n),
    );
  }

  Widget _buildDocumentTile({
    required BookingDocument document,
    required AppLocalizations l10n,
  }) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final createdAt = document.createdAt;
        final busy = downloadingId == document.id;
        return Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: Icon(
                    Icons.description_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        document.fileName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        document.documentType,
                        style: theme.textTheme.bodySmall,
                      ),
                      if (createdAt != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormat.yMMMd(l10n.localeName)
                              .format(createdAt.toLocal()),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconActionButton(
                  icon: busy
                      ? Icons.hourglass_top_rounded
                      : Icons.download_outlined,
                  tooltip: l10n.bookingDownload,
                  onPressed: busy ? null : () => onDownload(document),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
