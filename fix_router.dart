import 'dart:io';

void main() {
  final file = File('backend/src/router.js');
  var content = file.readAsStringSync();
  
  content = content.replaceAll(
    "import { triggerScoreDecay } from './controllers/systemJobsController.js';",
    "// import { triggerScoreDecay } from './controllers/systemJobsController.js';"
  );
  
  content = content.replaceAll(
    "router.post('/v1/system/jobs/score-decay',      triggerScoreDecay);",
    "// router.post('/v1/system/jobs/score-decay',      triggerScoreDecay);"
  );
  
  file.writeAsStringSync(content);
}
