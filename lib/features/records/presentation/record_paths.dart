String recordListPath(String entityKey) =>
    '/r/${Uri.encodeComponent(entityKey)}';
String recordDetailPath(String entityKey, String id) =>
    '${recordListPath(entityKey)}/${Uri.encodeComponent(id)}';
String recordEditPath(String entityKey, String id) =>
    '${recordDetailPath(entityKey, id)}/edit';
String recordCreatePath(String entityKey) => '${recordListPath(entityKey)}/new';
