enum SafetyTool {
  protection(
    'NCII Protection',
    'Image privacy',
    'Find reporting options for threats or sharing of intimate images without consent. Bubble does not accept images or file reports in this preview.',
  ),
  twin(
    'Twinning',
    'Pair by consent',
    'Both people will need to agree before pairing. Pairing and location sharing are unavailable here.',
  ),
  walk(
    'Walk With Me',
    'Journey check-ins',
    'This preview cannot start a journey, track a route or notify anyone if you are overdue.',
  ),
  contacts(
    'Trusted Contacts',
    'Your support circle',
    'You will be able to choose people to contact in an emergency. This preview does not read your address book or contact anyone.',
  ),
  call(
    'Fake Call',
    'Simulated ring',
    'A simulated incoming call is planned. This preview cannot ring your phone or place a call.',
  ),
  resources('Safety Resources', 'Reporting links', '');

  const SafetyTool(this.title, this.subtitle, this.description);
  final String title, subtitle, description;
}
