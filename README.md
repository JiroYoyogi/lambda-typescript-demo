node -e '
const fs = require("node:fs");

console.log(JSON.stringify({
  revisionType: "AppSpecContent",
  appSpecContent: {
    content: fs.readFileSync("resources/appspec.yaml", "utf8")
  }
}));
' > revision.json


```
aws deploy create-deployment \
  --application-name lambda-typescript-demo \
  --deployment-group-name prod \
  --revision file://resources/revision.json \
  --description "Deploy version 2"
  ```