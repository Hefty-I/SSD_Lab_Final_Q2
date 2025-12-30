import pytest
from app import app, tasks

@pytest.fixture
def client():
    """Create a test client for the Flask application"""
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

@pytest.fixture
def reset_tasks():
    """Reset tasks to initial state before each test"""
    global tasks
    tasks.clear()
    tasks.extend([
        {"id": 1, "title": "Learn Flask", "completed": False},
        {"id": 2, "title": "Build CI/CD Pipeline", "completed": False},
        {"id": 3, "title": "Deploy with Jenkins", "completed": False}
    ])
    yield
    tasks.clear()
    tasks.extend([
        {"id": 1, "title": "Learn Flask", "completed": False},
        {"id": 2, "title": "Build CI/CD Pipeline", "completed": False},
        {"id": 3, "title": "Deploy with Jenkins", "completed": False}
    ])

class TestHomeRoute:
    """Test cases for home route"""
    
    def test_home_page_loads(self, client, reset_tasks):
        """Test that home page loads successfully"""
        response = client.get('/')
        assert response.status_code == 200
        assert b'Flask Task Manager' in response.data
    
    def test_home_page_displays_tasks(self, client, reset_tasks):
        """Test that home page displays tasks"""
        response = client.get('/')
        assert b'Learn Flask' in response.data
        assert b'Build CI/CD Pipeline' in response.data

class TestHealthRoute:
    """Test cases for health check endpoint"""
    
    def test_health_check(self, client):
        """Test health check endpoint returns healthy status"""
        response = client.get('/health')
        assert response.status_code == 200
        json_data = response.get_json()
        assert json_data['status'] == 'healthy'
        assert 'message' in json_data

class TestTaskAPI:
    """Test cases for Task API endpoints"""
    
    def test_get_all_tasks(self, client, reset_tasks):
        """Test getting all tasks"""
        response = client.get('/api/tasks')
        assert response.status_code == 200
        json_data = response.get_json()
        assert 'tasks' in json_data
        assert json_data['count'] == 3
    
    def test_get_single_task(self, client, reset_tasks):
        """Test getting a single task by ID"""
        response = client.get('/api/tasks/1')
        assert response.status_code == 200
        json_data = response.get_json()
        assert json_data['task']['id'] == 1
        assert json_data['task']['title'] == 'Learn Flask'
    
    def test_get_nonexistent_task(self, client, reset_tasks):
        """Test getting a task that doesn't exist"""
        response = client.get('/api/tasks/999')
        assert response.status_code == 404
        json_data = response.get_json()
        assert 'error' in json_data
    
    def test_create_task(self, client, reset_tasks):
        """Test creating a new task"""
        new_task = {"title": "New Test Task", "completed": False}
        response = client.post('/api/tasks', 
                               json=new_task,
                               content_type='application/json')
        assert response.status_code == 201
        json_data = response.get_json()
        assert json_data['task']['title'] == 'New Test Task'
        assert 'message' in json_data
    
    def test_create_task_without_title(self, client, reset_tasks):
        """Test creating a task without title fails"""
        response = client.post('/api/tasks', 
                               json={},
                               content_type='application/json')
        assert response.status_code == 400
        json_data = response.get_json()
        assert 'error' in json_data
    
    def test_update_task(self, client, reset_tasks):
        """Test updating an existing task"""
        update_data = {"title": "Updated Task", "completed": True}
        response = client.put('/api/tasks/1',
                              json=update_data,
                              content_type='application/json')
        assert response.status_code == 200
        json_data = response.get_json()
        assert json_data['task']['title'] == 'Updated Task'
        assert json_data['task']['completed'] == True
    
    def test_update_nonexistent_task(self, client, reset_tasks):
        """Test updating a task that doesn't exist"""
        update_data = {"title": "Updated Task"}
        response = client.put('/api/tasks/999',
                              json=update_data,
                              content_type='application/json')
        assert response.status_code == 404
    
    def test_delete_task(self, client, reset_tasks):
        """Test deleting a task"""
        response = client.delete('/api/tasks/1')
        assert response.status_code == 200
        json_data = response.get_json()
        assert 'message' in json_data
        
        # Verify task is deleted
        get_response = client.get('/api/tasks/1')
        assert get_response.status_code == 404
    
    def test_delete_nonexistent_task(self, client, reset_tasks):
        """Test deleting a task that doesn't exist"""
        response = client.delete('/api/tasks/999')
        assert response.status_code == 404

class TestTaskOperations:
    """Test cases for complex task operations"""
    
    def test_task_count_increases_on_create(self, client, reset_tasks):
        """Test that task count increases when creating a task"""
        # Get initial count
        response = client.get('/api/tasks')
        initial_count = response.get_json()['count']
        
        # Create a new task
        new_task = {"title": "Count Test Task"}
        client.post('/api/tasks', json=new_task, content_type='application/json')
        
        # Get new count
        response = client.get('/api/tasks')
        new_count = response.get_json()['count']
        
        assert new_count == initial_count + 1
    
    def test_task_count_decreases_on_delete(self, client, reset_tasks):
        """Test that task count decreases when deleting a task"""
        # Get initial count
        response = client.get('/api/tasks')
        initial_count = response.get_json()['count']
        
        # Delete a task
        client.delete('/api/tasks/1')
        
        # Get new count
        response = client.get('/api/tasks')
        new_count = response.get_json()['count']
        
        assert new_count == initial_count - 1
