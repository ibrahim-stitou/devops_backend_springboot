package org.example.devops_backend_springboot.controller;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
public class HealthControllerTest {

    @Autowired
    private HealthController healthController;

    @Test
    public void testHealthEndpoint() {
        var response = healthController.health();
        
        assertNotNull(response);
        assertEquals(200, response.getStatusCode().value());
        
        Map<String, String> body = response.getBody();
        assertNotNull(body);
        assertEquals("UP", body.get("status"));
        assertEquals("Application is running!", body.get("message"));
        assertEquals("1.0.0", body.get("version"));
    }

    @Test
    public void testHelloEndpoint() {
        var response = healthController.hello();
        
        assertNotNull(response);
        assertEquals(200, response.getStatusCode().value());
        
        Map<String, String> body = response.getBody();
        assertNotNull(body);
        assertEquals("Hello from DevOps Backend!", body.get("message"));
    }
}



