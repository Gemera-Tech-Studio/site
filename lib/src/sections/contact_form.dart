import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content.dart';
import '../design/action_button.dart';
import '../design/form_controls.dart';
import '../design/tokens.dart';
import '../enquiry_client.dart';

/// The contact page's form: name, email or phone, optional company and
/// plan, and a message. Posts `kind: "contact"`, `source: "gts-contact"`.
class ContactForm extends ConsumerStatefulWidget {
  const ContactForm({super.key, required this.compact, this.initialPlan});

  final bool compact;

  /// Preselected plan id (from `/contact?plan=growth`).
  final String? initialPlan;

  @override
  ConsumerState<ContactForm> createState() => _ContactFormState();
}

enum _Field { name, contact, message }

class _ContactFormState extends ConsumerState<ContactForm> {
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _company = TextEditingController();
  final _message = TextEditingController();
  late String? _plan = _validPlan(widget.initialPlan);

  final _errors = <_Field>{};
  bool _sending = false;
  bool _sent = false;
  String? _status;

  static String? _validPlan(String? id) =>
      planOptions.containsKey(id) ? id : null;

  /// id → label, as the service's `ContactOptions.plans`.
  static final planOptions = {
    for (final p in plans) p.id: p.label,
    'unsure': SiteCopy.planUnsure,
  };

  @override
  void dispose() {
    for (final c in [_name, _contact, _company, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final errors = {
      if (_name.text.trim().isEmpty) _Field.name,
      if (!isPlausibleContact(_contact.text)) _Field.contact,
      if (_message.text.trim().isEmpty) _Field.message,
    };
    if (errors.isNotEmpty) {
      setState(() {
        _errors
          ..clear()
          ..addAll(errors);
        _status = switch (errors.first) {
          _Field.name => SiteCopy.nameRequired,
          _Field.contact => SiteCopy.contactInvalid,
          _Field.message => SiteCopy.messageRequired,
        };
      });
      return;
    }
    setState(() {
      _errors.clear();
      _sending = true;
      _status = null;
    });
    final result = await ref
        .read(enquiryClientProvider)
        .submitContact(
          name: _name.text,
          contact: _contact.text,
          company: _company.text,
          plan: _plan,
          message: _message.text,
        );
    if (!mounted) return;
    setState(() {
      _sending = false;
      switch (result) {
        case EnquiryReceived():
          _sent = true;
          _status = SiteCopy.formReceived;
        case EnquiryRefused(:final message):
          _status = message;
        case EnquiryRateLimited():
          _status = SiteCopy.rateLimited;
        case EnquiryFailed():
          _status = SiteCopy.sendFailed;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final height = compact ? GtsLayout.touchTarget : GtsLayout.controlHeight;
    const gap = SizedBox(height: 16);

    if (_sent) {
      return Semantics(
        liveRegion: true,
        child: Text(
          _status!,
          style: GtsType.body.copyWith(color: GtsColors.grey700),
        ),
      );
    }

    final name = SiteTextField(
      controller: _name,
      hint: SiteCopy.fieldName,
      height: height,
      error: _errors.contains(_Field.name),
      autofillHints: const [AutofillHints.name],
      textInputAction: TextInputAction.next,
      maxLength: 100,
    );
    final contact = SiteTextField(
      controller: _contact,
      hint: SiteCopy.fieldContact,
      height: height,
      error: _errors.contains(_Field.contact),
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.next,
      maxLength: 254,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          name,
          gap,
          contact,
        ] else
          Row(
            children: [
              Expanded(child: name),
              const SizedBox(width: 16),
              Expanded(child: contact),
            ],
          ),
        gap,
        SiteTextField(
          controller: _company,
          hint: SiteCopy.fieldCompany,
          height: height,
          autofillHints: const [AutofillHints.organizationName],
          textInputAction: TextInputAction.next,
          maxLength: 150,
        ),
        const SizedBox(height: 28),
        Text(SiteCopy.fieldPlan, style: GtsType.fieldHint),
        const SizedBox(height: 12),
        ChoiceChips(
          options: planOptions,
          selected: _plan,
          onSelected: (id) => setState(() => _plan = id),
        ),
        const SizedBox(height: 28),
        SiteTextField(
          controller: _message,
          hint: SiteCopy.fieldMessage,
          maxLines: 6,
          error: _errors.contains(_Field.message),
          keyboardType: TextInputType.multiline,
          maxLength: 4000,
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            ActionButton(
              label: SiteCopy.submit,
              style: ActionButtonStyle.filled,
              height: height,
              busy: _sending,
              onPressed: _submit,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: AnimatedSwitcher(
                duration: GtsMotion.standard,
                child: _status == null
                    ? const SizedBox.shrink()
                    : Semantics(
                        key: ValueKey(_status),
                        liveRegion: true,
                        child: Text(
                          _status!,
                          style: GtsType.status.copyWith(
                            color: GtsColors.accent,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
