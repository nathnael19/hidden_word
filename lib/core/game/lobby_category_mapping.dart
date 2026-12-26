/// Maps legacy room-lobby chip labels to [WordRepository] / words.json category ids.
const Map<String, String> kLobbyCategoryLabelToId = {
  'Traditional Food': 'food',
  'Heritage Sites': 'places',
  'Ethiopian Culture': 'culture',
  'Sports': 'sports',
};

/// Resolves selected lobby values (category ids or legacy labels) to words.json ids.
List<String> resolveCategoryIdsFromLobby(List<String> selected) {
  if (selected.isEmpty) return ['food'];
  final ids = selected
      .map((item) => kLobbyCategoryLabelToId[item] ?? item)
      .where((id) => id.isNotEmpty)
      .toSet()
      .toList();
  return ids.isEmpty ? ['food'] : ids;
}
