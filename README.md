# VIBEanalyzer

**VIBEanalyzer** is an intelligent data analysis platform that leverages the power of Google's Gemini AI to transform raw datasets into actionable insights. It offers a conversational interface for exploring data, generating comprehensive reports with complex math/statistical analysis, and exporting results in professional formats (PDF, text, LaTeX, Markdown).

## 🚀 Key Features

*   **AI-Powered Analysis**: Chat with your data using natural language backed by Google Gemini.
*   **Conversational Interface**: A modern, responsive chat UI with robust Markdown and math (LaTeX) rendering.
*   **Automated Reporting**: Generates structured reports with executive summaries, data tables, and statistical insights.
*   **Multi-Format Export**: PDF , Latex , Markdown , Plain Text
*   **Dataset Integration**: Upload and analyze CSV files directly within the chat context.
*   **Security**: Firebase Authentication for secure user management.

## 🛠️ Tech Stack

### Backend (API)
*   **Framework**: Ruby on Rails 8.1.1
*   **Database**: SQLite3
*   **AI Engine**: `gemini-ai` gem (Google Gemini API)
*   **PDF Generation**: `wicked_pdf` / `wkhtmltopdf`
*   **Server**: Puma 5.0+

### Frontend (Client)
*   **Framework**: Next.js 16.1.0 (React 19)
*   **Styling**: Tailwind CSS v4
*   **HTTP Client**: Axios
*   **Authentication**: Firebase Auth
*   **Rendering**:
    *   `react-markdown`, `remark-gfm` (GFM Support)
    *   `remark-math`, `rehype-katex` (Math/LaTeX Rendering)
    *   `html2canvas`, `jspdf` (Client-side PDF generation)

## 📦 Installation & Setup

### Prerequisites
*   **Ruby**: 3.2+
*   **Node.js**: 20+
*   **Bundler**: `gem install bundler`

### 1. Backend Setup

1.  Navigate to the root directory:
    ```bash
    cd My_anti_NLM
    ```
2.  Install Ruby dependencies:
    ```bash
    bundle install
    ```
3.  Set up the database:
    ```bash
    rails db:migrate
    ```
4.  Configure Environment Variables:
    *   Ensure `.env` contains your `GEMINI_API_KEY`.
    *   Ensure `config/firebase_service_account.json` is present for Auth.
5.  Start the Rails server (runs on port 3001):
    ```bash
    rails s -p 3001
    ```

### 2. Frontend Setup

1.  Navigate to the frontend directory:
    ```bash
    cd frontend
    ```
2.  Install Node dependencies:
    ```bash
    npm install
    ```
3.  Start the Next.js development server (runs on port 3000):
    ```bash
    npm run dev
    ```

## 🖥️ Usage

1.  Open your browser and navigate to `http://localhost:3000`.
2.  Sign up or Log in via Firebase Authentication.
3.  Create a new **Project** from the sidebar.
4.  Use the chat interface to:
    *   **Analyze Data**: Type "/dataset" to upload a CSV.
    *   **Generate Reports**: Ask the AI to "generate a report on sales trends".
    *   **Export**: Use the **Report Panel** (right sidebar) to export your analysis as PDF, LaTeX, or Markdown.

## 🤝 Contributing

1.  Fork the repository.
2.  Create your feature branch (`git checkout -b feature/AmazingFeature`).
3.  Commit your changes (`git commit -m 'Add some AmazingFeature'`).
4.  Push to the branch (`git push origin feature/AmazingFeature`).
5.  Open a Pull Request.

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
