# Contributing to Digital Healthcare Assistance

First off, thank you for considering contributing to Digital Healthcare Assistance! It's people like you that make this application such a great tool for healthcare management.

## Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the [issues list](https://github.com/asadullah098/digital-healthcare-assistance/issues) as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

* **Use a clear and descriptive title**
* **Describe the exact steps which reproduce the problem** in as many details as possible
* **Provide specific examples to demonstrate the steps**
* **Describe the behavior you observed after following the steps** and point out what exactly is the problem with that behavior
* **Explain which behavior you expected to see instead and why**
* **Include screenshots and animated GIFs if possible**
* **Include your environment** (OS, Flutter version, device/emulator details)

### Suggesting Enhancements

Enhancement suggestions are tracked as [GitHub issues](https://github.com/asadullah098/digital-healthcare-assistance/issues). When creating an enhancement suggestion, please include:

* **Use a clear and descriptive title** for the issue
* **Provide a step-by-step description of the suggested enhancement** in as many details as possible
* **Provide specific examples to demonstrate the steps**
* **Describe the current behavior** and **the expected behavior**
* **Explain why this enhancement would be useful** to most users

### Pull Requests

* Fill in the required template
* Follow the Dart/Flutter style guides
* Include appropriate test cases
* End all files with a newline
* Avoid platform-dependent code

## Development Setup

### Prerequisites
- Flutter SDK (v3.9.2 or higher)
- Dart SDK (v3.9.2 or higher)
- Android Studio / Xcode
- Git

### Local Setup Steps

1. **Fork the repository**
   ```bash
   # Navigate to https://github.com/asadullah098/digital-healthcare-assistance
   # Click "Fork" button
   ```

2. **Clone your fork**
   ```bash
   git clone https://github.com/YOUR_GITHUB_USERNAME/digital-healthcare-assistance.git
   cd digital-healthcare-assistance
   ```

3. **Add upstream remote**
   ```bash
   git remote add upstream https://github.com/asadullah098/digital-healthcare-assistance.git
   ```

4. **Install dependencies**
   ```bash
   flutter pub get
   ```

5. **Set up Firebase**
   - Create a Firebase project
   - Download configuration files
   - Place `google-services.json` in `android/app/`
   - Place `GoogleService-Info.plist` in `ios/Runner/`

6. **Set up Groq API**
   ```bash
   # Set environment variable for development
   export GROQ_API_KEY='your_api_key_here'
   ```

7. **Run the app**
   ```bash
   flutter run --dart-define=GROQ_API_KEY=$GROQ_API_KEY
   ```

## Styleguides

### Dart/Flutter Code Style

* Follow the official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
* Use meaningful variable names
* Add documentation comments for public APIs
* Keep functions small and focused
* Use const constructors where possible

### Example:

```dart
/// Calculates the user's health score based on symptoms.
/// 
/// [symptoms] - List of reported symptoms
/// Returns a score between 0 and 100
int calculateHealthScore(List<String> symptoms) {
  // Implementation here
  return healthScore;
}
```

### Commit Messages

* Use the present tense ("Add feature" not "Added feature")
* Use the imperative mood ("Move cursor to..." not "Moves cursor to...")
* Limit the first line to 72 characters or less
* Reference issues and pull requests liberally after the first line
* Example:
  ```
  Add symptom analysis feature
  
  - Integrate Groq API for AI analysis
  - Add symptom input screen
  - Display results to users
  
  Closes #123
  ```

### File Organization

* One public class per file
* Keep related functionality together
* Use meaningful file names
* Follow the existing project structure

## Testing

* Write tests for new features
* Run tests before submitting PR
* Aim for >80% code coverage

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage
```

## Documentation

* Update README.md if you change functionality
* Add comments to complex logic
* Update API documentation in code
* Include examples for new features

## Pull Request Process

1. **Update your fork**
   ```bash
   git fetch upstream
   git rebase upstream/main
   ```

2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Write clean, well-documented code
   - Follow the styleguides
   - Test your changes thoroughly

4. **Commit your changes**
   ```bash
   git commit -m "Add your commit message"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Create a Pull Request**
   - Fill in the PR template
   - Link to related issues
   - Include screenshots if UI changes
   - Wait for review

### PR Template

```markdown
## Description
Brief description of what this PR does

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Related Issues
Closes #(issue number)

## Testing
- [ ] Tested on Android
- [ ] Tested on iOS
- [ ] All tests pass
- [ ] Added new tests

## Screenshots (if applicable)
Add screenshots of the changes

## Checklist
- [ ] My code follows the styleguide
- [ ] I have updated documentation
- [ ] I have added tests
- [ ] All tests pass locally
```

## Additional Notes

### Issue and Pull Request Labels

* `bug` - Something isn't working
* `enhancement` - New feature or request
* `documentation` - Documentation improvement
* `good first issue` - Good for newcomers
* `help wanted` - Extra attention needed
* `question` - Further information requested
* `wontfix` - This will not be worked on

### Project Board

Check out our [Project Board](https://github.com/asadullah098/digital-healthcare-assistance/projects) to see what we're currently working on.

## Recognition

Contributors will be recognized in:
* The README.md file
* The GitHub contributors page
* Release notes for significant contributions

## Questions?

Feel free to open an issue with the label "question" or reach out to the maintainers.

Thank you for contributing! 🎉
