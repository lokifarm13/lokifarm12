<?php
$extensions = get_loaded_extensions();
sort($extensions, SORT_NATURAL | SORT_FLAG_CASE);
?>
<!doctype html>
<html lang="ru">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>PHP в Docker</title>
  <style>
    body { font: 16px/1.6 system-ui, sans-serif; color: #172033; background: #f5f7fb; }
    main { max-width: 700px; margin: 3rem auto; padding: 1.5rem 2rem; background: white; }
    code { color: #334e86; }
  </style>
</head>
<body>
  <main>
    <h1>Привет из PHP в Docker!</h1>
    <p>Версия PHP: <code><?= htmlspecialchars(phpversion(), ENT_QUOTES, 'UTF-8') ?></code></p>
    <h2>Загруженные расширения</h2>
    <p><?= htmlspecialchars(implode(', ', $extensions), ENT_QUOTES, 'UTF-8') ?></p>
  </main>
</body>
</html>
