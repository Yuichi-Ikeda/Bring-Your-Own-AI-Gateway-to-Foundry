az deployment group create --resource-group Foundry-Sweden-group --template-file connection-modelgateway.bicep --parameters @samples/parameters-static-yuichii.json --parameters apiKey=545cbae7d1df45fe83f32faf676bbe6e


{
  "id": "/subscriptions/9c53b2f0-860f-4c8d-a3a4-818e1b3fadaa/resourceGroups/Foundry-Sweden-group/providers/Microsoft.Resources/deployments/connection-modelgateway",        
  "location": null,
  "name": "connection-modelgateway",
  "properties": {
    "correlationId": "da808b6b-d9db-4221-8591-512ff29d5d38",
    "debugSetting": null,
    "dependencies": [],
    "diagnostics": null,
    "duration": "PT10.0715165S",
    "error": null,
    "extensions": null,
    "mode": "Incremental",
    "onErrorDeployment": null,
    "outputResources": [
      {
        "apiVersion": null,
        "extension": null,
        "id": "/subscriptions/9c53b2f0-860f-4c8d-a3a4-818e1b3fadaa/resourceGroups/Foundry-Sweden-group/providers/Microsoft.CognitiveServices/accounts/Foundry-Sweden-yuichii/projects/proj-swweden-yuichii-default/connections/apim-japaneast-yuichii-connection",
        "identifiers": null,
        "resourceGroup": "Foundry-Sweden-group",
        "resourceType": null
      }
    ],
    "outputs": {
      "connectionName": {
        "type": "String",
        "value": "apim-japaneast-yuichii-connection"
      },
      "hasCustomHeaders": {
        "type": "Bool",
        "value": false
      },
      "hasModelDiscovery": {
        "type": "Bool",
        "value": false
      },
      "hasStaticModels": {
        "type": "Bool",
        "value": true
      },
      "metadata": {
        "type": "Object",
        "value": {
          "deploymentInPath": "false",
          "inferenceAPIVersion": "",
          "models": "[{\"name\":\"gpt-4.1\",\"properties\":{\"model\":{\"name\":\"gpt-4.1\",\"version\":\"2025-04-14\",\"format\":\"OpenAI\"}}},{\"name\":\"gpt-5.2\",\"properties\":{\"model\":{\"name\":\"gpt-5.2\",\"version\":\"2025-12-11\",\"format\":\"OpenAI\"}}}]"
        }
      },
      "targetUrl": {
        "type": "String",
        "value": "https://apim-japaneast-yuichii.azure-api.net"
      }
    },
    "parameters": {
      "apiKey": {
        "type": "SecureString"
      },
      "authConfig": {
        "type": "Object",
        "value": {}
      },
      "authType": {
        "type": "String",
        "value": "ApiKey"
      },
      "clientId": {
        "type": "String",
        "value": ""
      },
      "clientSecret": {
        "type": "SecureString"
      },
      "connectionName": {
        "type": "String",
        "value": "apim-japaneast-yuichii-connection"
      },
      "customHeaders": {
        "type": "Object",
        "value": {}
      },
      "deploymentAPIVersion": {
        "type": "String",
        "value": ""
      },
      "deploymentInPath": {
        "type": "String",
        "value": "false"
      },
      "deploymentProvider": {
        "type": "String",
        "value": ""
      },
      "gatewayName": {
        "type": "String",
        "value": "apim-japaneast-yuichii"
      },
      "getModelEndpoint": {
        "type": "String",
        "value": ""
      },
      "inferenceAPIVersion": {
        "type": "String",
        "value": ""
      },
      "isSharedToAll": {
        "type": "Bool",
        "value": false
      },
      "listModelsEndpoint": {
        "type": "String",
        "value": ""
      },
      "projectResourceId": {
        "type": "String",
        "value": "/subscriptions/9c53b2f0-860f-4c8d-a3a4-818e1b3fadaa/resourceGroups/Foundry-Sweden-group/providers/Microsoft.CognitiveServices/accounts/Foundry-Sweden-yuichii/projects/proj-swweden-yuichii-default"
      },
      "scopes": {
        "type": "Array",
        "value": []
      },
      "staticModels": {
        "type": "Array",
        "value": [
          {
            "name": "gpt-4.1",
            "properties": {
              "model": {
                "format": "OpenAI",
                "name": "gpt-4.1",
                "version": "2025-04-14"
              }
            }
          },
          {
            "name": "gpt-5.2",
            "properties": {
              "model": {
                "format": "OpenAI",
                "name": "gpt-5.2",
                "version": "2025-12-11"
              }
            }
          }
        ]
      },
      "targetUrl": {
        "type": "String",
        "value": "https://apim-japaneast-yuichii.azure-api.net"
      },
      "tokenUrl": {
        "type": "String",
        "value": ""
      }
    },
    "parametersLink": null,
    "providers": [
      {
        "id": null,
        "namespace": "Microsoft.Resources",
        "providerAuthorizationConsentState": null,
        "registrationPolicy": null,
        "registrationState": null,
        "resourceTypes": [
          {
            "aliases": null,
            "apiProfiles": null,
            "apiVersions": null,
            "capabilities": null,
            "defaultApiVersion": null,
            "locationMappings": null,
            "locations": [
              null
            ],
            "properties": null,
            "resourceType": "deployments",
            "zoneMappings": null
          }
        ]
      }
    ],
    "provisioningState": "Succeeded",
    "templateHash": "17241521535998536253",
    "templateLink": null,
    "timestamp": "2026-02-09T05:14:58.104416+00:00",
            "locations": [
              null
            ],
            "properties": null,
            "resourceType": "deployments",
            "zoneMappings": null
          }
        ]
      }
    ],
    "provisioningState": "Succeeded",
    "templateHash": "17241521535998536253",
    "templateLink": null,
    "timestamp": "2026-02-09T05:14:58.104416+00:00",
    "validatedResources": null,
    "validationLevel": null
  },
  "resourceGroup": "Foundry-Sweden-group",
  "tags": null,
  "type": "Microsoft.Resources/deployments"
}