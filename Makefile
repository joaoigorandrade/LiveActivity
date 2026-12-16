TEAM_ID ?=
BACKEND_URL ?= http://localhost:3000
ORDER_ID ?= local
APP := .build/Build/Products/Debug-iphonesimulator/LiveActivityDemo.app
TUIST := TUIST_TEAM_ID=$(TEAM_ID) TUIST_BACKEND_URL=$(BACKEND_URL) tuist

generate:
	$(TUIST) generate --no-open

open:
	$(TUIST) generate

build: generate
	xcodebuild build -workspace LiveActivityDemo.xcworkspace -scheme LiveActivityDemo \
		-destination 'generic/platform=iOS Simulator' -derivedDataPath .build -quiet

run: build
	xcrun simctl install booted $(APP)
	xcrun simctl launch booted com.example.liveactivity

clean:
	rm -rf .build *.xcodeproj *.xcworkspace Derived

backend:
	cd backend && node --env-file-if-exists=.env server.mjs

push-start:
	curl -X POST $(BACKEND_URL)/activity/start -d '{"orderId": "$(ORDER_ID)", "state": {"status": "Preparing", "progress": 0.1, "imageURL": "https://picsum.photos/id/1080/200/200"}}'

push-update:
	curl -X POST $(BACKEND_URL)/activity/update -d '{"orderId": "$(ORDER_ID)", "state": {"status": "On the way", "progress": 0.6, "imageURL": "https://picsum.photos/id/1062/200/200"}}'

push-end:
	curl -X POST $(BACKEND_URL)/activity/end -d '{"orderId": "$(ORDER_ID)", "state": {"status": "Delivered", "progress": 1, "imageURL": "https://picsum.photos/id/1062/200/200"}}'

.PHONY: generate open build run clean backend push-start push-update push-end
