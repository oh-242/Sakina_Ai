package org.sakinaai.sakina_ai.metrics.service;

import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.metrics.dto.TaskItem;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class TaskService {

    private final UserMetricsService userMetricsService;

    public List<TaskItem> getTasks(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder metricsData = userDetails.getMetricsData();
        if (metricsData == null || metricsData.getTasks() == null) {
            return List.of();
        }
        return List.copyOf(metricsData.getTasks());
    }

    public TaskItem addTask(TaskItem task, UserDetailsImpl userDetails, String password) {
        UserDetailsImpl.MetricsDataHolder metricsData = ensureMetricsData(userDetails);
        List<TaskItem> tasks = new ArrayList<>(metricsData.getTasks() != null ? metricsData.getTasks() : List.of());

        TaskItem taskWithId = task.id() != null ? task : new TaskItem(
            UUID.randomUUID(),
            task.title(),
            task.description(),
            task.deadline(),
            task.completed()
        );

        tasks.add(taskWithId);
        metricsData.setTasks(tasks);
        userDetails.setMetricsData(metricsData);
        userMetricsService.saveMetricsDataHolder(userDetails, password);
        return taskWithId;
    }

    public TaskItem updateTask(UUID taskId, TaskItem updated, UserDetailsImpl userDetails, String password) {
        UserDetailsImpl.MetricsDataHolder metricsData = ensureMetricsData(userDetails);
        List<TaskItem> tasks = new ArrayList<>(metricsData.getTasks() != null ? metricsData.getTasks() : List.of());

        int index = findTaskIndex(tasks, taskId);
        if (index == -1) {
            throw new IllegalArgumentException("Task not found");
        }

        tasks.set(index, updated);
        metricsData.setTasks(tasks);
        userDetails.setMetricsData(metricsData);
        userMetricsService.saveMetricsDataHolder(userDetails, password);
        return updated;
    }

    public void deleteTask(UUID taskId, UserDetailsImpl userDetails, String password) {
        UserDetailsImpl.MetricsDataHolder metricsData = ensureMetricsData(userDetails);
        List<TaskItem> tasks = new ArrayList<>(metricsData.getTasks() != null ? metricsData.getTasks() : List.of());

        int index = findTaskIndex(tasks, taskId);
        if (index == -1) {
            throw new IllegalArgumentException("Task not found");
        }

        tasks.remove(index);
        metricsData.setTasks(tasks);
        userDetails.setMetricsData(metricsData);
        userMetricsService.saveMetricsDataHolder(userDetails, password);
    }

    public TaskItem toggleComplete(UUID taskId, UserDetailsImpl userDetails, String password) {
        UserDetailsImpl.MetricsDataHolder metricsData = ensureMetricsData(userDetails);
        List<TaskItem> tasks = new ArrayList<>(metricsData.getTasks() != null ? metricsData.getTasks() : List.of());

        int index = findTaskIndex(tasks, taskId);
        if (index == -1) {
            throw new IllegalArgumentException("Task not found");
        }

        TaskItem old = tasks.get(index);
        TaskItem updated = new TaskItem(
            old.id(),
            old.title(),
            old.description(),
            old.deadline(),
            !old.completed()
        );
        tasks.set(index, updated);
        metricsData.setTasks(tasks);
        userDetails.setMetricsData(metricsData);
        userMetricsService.saveMetricsDataHolder(userDetails, password);
        return updated;
    }

    private UserDetailsImpl.MetricsDataHolder ensureMetricsData(UserDetailsImpl userDetails) {
        UserDetailsImpl.MetricsDataHolder metricsData = userDetails.getMetricsData();
        if (metricsData == null) {
            metricsData = new UserDetailsImpl.MetricsDataHolder();
            userDetails.setMetricsData(metricsData);
        }
        return metricsData;
    }

    private int findTaskIndex(List<TaskItem> tasks, UUID taskId) {
        for (int i = 0; i < tasks.size(); i++) {
            if (tasks.get(i).id().equals(taskId)) {
                return i;
            }
        }
        return -1;
    }
}
