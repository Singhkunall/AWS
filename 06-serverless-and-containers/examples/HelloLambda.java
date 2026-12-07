package com.example.lambda;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import java.util.Map;

/**
 * Sample Java AWS Lambda Handler for Eclipse / Maven projects.
 * Dependency required in pom.xml: com.amazonaws:aws-lambda-java-core:1.2.3
 */
public class HelloLambda implements RequestHandler<Map<String, Object>, String> {

    @Override
    public String handleRequest(Map<String, Object> input, Context context) {
        context.getLogger().log("Input received: " + input + "\n");
        Object name = input.getOrDefault("name", "AWS Learner");
        return "Hello from Java Lambda, " + name + "! RequestId=" + context.getAwsRequestId();
    }
}
