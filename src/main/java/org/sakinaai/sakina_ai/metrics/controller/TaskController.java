package org.sakinaai.sakina_ai.metrics.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.metrics.dto.TaskItem;
import org.sakinaai.sakina_ai.metrics.service.TaskService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/tasks")
@RequiredArgsConstructor
public class TaskController {

    private final TaskService taskService;

    @GetMapping
    public ResponseEntity<List<TaskItem>> getTasks(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        return ResponseEntity.ok(taskService.getTasks(userDetails));
    }

    @PostMapping
    public ResponseEntity<TaskItem> addTask(
            @Valid @RequestBody TaskItem task,
            @AuthenticationPrincipal UserDetailsImpl userDetails) {
        if (userDetails.getRawPassword() == null) {
            return ResponseEntity.status(401).build();
        }
        return ResponseEntity.ok(taskService.addTask(task, userDetails, userDetails.getRawPassword()));
    }

    @PutMapping("/{taskId}")
    public ResponseEntity<TaskItem> updateTask(
            @PathVariable UUID taskId,
            @Valid @RequestBody TaskItem task,
            @AuthenticationPrincipal UserDetailsImpl userDetails) {
        if (userDetails.getRawPassword() == null) {
            return ResponseEntity.status(401).build();
        }
        if (!taskId.equals(task.id())) {
            return ResponseEntity.badRequest().build();
        }
        return ResponseEntity.ok(taskService.updateTask(taskId, task, userDetails, userDetails.getRawPassword()));
    }

    @DeleteMapping("/{taskId}")
    public ResponseEntity<Void> deleteTask(
            @PathVariable UUID taskId,
            @AuthenticationPrincipal UserDetailsImpl userDetails) {
        if (userDetails.getRawPassword() == null) {
            return ResponseEntity.status(401).build();
        }
        taskService.deleteTask(taskId, userDetails, userDetails.getRawPassword());
        return ResponseEntity.ok().build();
    }

    @PatchMapping("/{taskId}/complete")
    public ResponseEntity<TaskItem> toggleComplete(
            @PathVariable UUID taskId,
            @AuthenticationPrincipal UserDetailsImpl userDetails) {
        if (userDetails.getRawPassword() == null) {
            return ResponseEntity.status(401).build();
        }
        return ResponseEntity.ok(taskService.toggleComplete(taskId, userDetails, userDetails.getRawPassword()));
    }
}
