#!/bin/bash

set -euo pipefail

# 現在prodが参照しているバージョンを取得
CURRENT_VERSION=$(aws lambda get-alias \
  --function-name "$FUNCTION_NAME" \
  --name "$ALIAS_NAME" \
  --query 'FunctionVersion' \
  --output text)

echo "Current version: $CURRENT_VERSION"

# Lambdaのコードを更新
aws lambda update-function-code \
  --function-name "$FUNCTION_NAME" \
  --zip-file fileb://dist/index.zip

# 更新完了まで待機
aws lambda wait function-updated-v2 \
  --function-name "$FUNCTION_NAME"

# 新しいバージョンを発行
TARGET_VERSION=$(aws lambda publish-version \
  --function-name "$FUNCTION_NAME" \
  --query 'Version' \
  --output text)

echo "Target version: $TARGET_VERSION"

# 同一バージョンへのデプロイを防止
if [ "$CURRENT_VERSION" = "$TARGET_VERSION" ]; then
  echo "No new version to deploy"
  exit 1
fi

# AppSpecを生成
cat > appspec.yaml <<EOF
version: 0.0

Resources:
  - CalculatorFunction:
      Type: AWS::Lambda::Function
      Properties:
        Name: $FUNCTION_NAME
        Alias: $ALIAS_NAME
        CurrentVersion: "$CURRENT_VERSION"
        TargetVersion: "$TARGET_VERSION"
EOF

# CodeDeployに渡すJSONを生成
node -e '
const fs = require("node:fs");

console.log(JSON.stringify({
  revisionType: "AppSpecContent",
  appSpecContent: {
    content: fs.readFileSync("appspec.yaml", "utf8")
  }
}));
' > revision.json

echo "Generated AppSpec:"
cat appspec.yaml