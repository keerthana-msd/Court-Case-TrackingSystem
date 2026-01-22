package com.controller;

import com.dao.ActivityLogDAO;
import com.dao.DocumentDAO;
import com.model.ActivityLog;
import com.model.Document;
import com.model.User;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.util.List;

@WebServlet("/upload/*")
public class DocumentUploadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIR = "uploads";
    private static final long MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB
    
    private DocumentDAO documentDAO;
    private ActivityLogDAO activityLogDAO;
    
    @Override
    public void init() {
        documentDAO = new DocumentDAO();
        activityLogDAO = new ActivityLogDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendRedirect(request.getContextPath() + "/case/");
            return;
        }
        
        if (pathInfo.startsWith("/list/")) {
            listDocuments(request, response);
        } else if (pathInfo.startsWith("/download/")) {
            downloadDocument(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        if (!ServletFileUpload.isMultipartContent(request)) {
            response.sendRedirect("case/?error=invalid_upload");
            return;
        }
        
        try {
            String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdir();
            }
            
            DiskFileItemFactory factory = new DiskFileItemFactory();
            ServletFileUpload upload = new ServletFileUpload(factory);
            upload.setFileSizeMax(MAX_FILE_SIZE);
            
            List<FileItem> items = upload.parseRequest(request);
            int caseId = 0;
            String documentType = "";
            FileItem fileItem = null;
            
            for (FileItem item : items) {
                if (item.isFormField()) {
                    if ("caseId".equals(item.getFieldName())) {
                        caseId = Integer.parseInt(item.getString());
                    } else if ("documentType".equals(item.getFieldName())) {
                        documentType = item.getString();
                    }
                } else {
                    fileItem = item;
                }
            }
            
            if (fileItem != null && caseId > 0) {
                String fileName = new File(fileItem.getName()).getName();
                String filePath = uploadPath + File.separator + System.currentTimeMillis() + "_" + fileName;
                File storeFile = new File(filePath);
                fileItem.write(storeFile);
                
                Document document = new Document();
                document.setCaseId(caseId);
                document.setDocumentName(fileName);
                document.setDocumentType(documentType);
                document.setFilePath(filePath);
                document.setFileSize(fileItem.getSize());
                document.setUploadedBy(user.getUserId());
                
                if (documentDAO.uploadDocument(document)) {
                    activityLogDAO.logActivity(new ActivityLog(user.getUserId(), user.getUsername(), 
                        "DOCUMENT_UPLOAD", "Uploaded document: " + fileName + " for case ID: " + caseId));
                    
                    // Redirect based on user role
                    if ("LAWYER".equals(user.getRole())) {
                        response.sendRedirect("dashboard?success=document_uploaded");
                    } else {
                        response.sendRedirect("case/view/" + caseId + "?success=document_uploaded");
                    }
                } else {
                    if ("LAWYER".equals(user.getRole())) {
                        response.sendRedirect("dashboard?error=upload_failed");
                    } else {
                        response.sendRedirect("case/view/" + caseId + "?error=upload_failed");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("case/?error=upload_exception");
        }
    }
    
    private void listDocuments(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String pathInfo = request.getPathInfo();
        int caseId = Integer.parseInt(pathInfo.substring("/list/".length()));
        
        List<Document> documents = documentDAO.getDocumentsByCase(caseId);
        request.setAttribute("documents", documents);
        request.setAttribute("caseId", caseId);
        request.getRequestDispatcher("/document-list.jsp").forward(request, response);
    }
    
    private void downloadDocument(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String pathInfo = request.getPathInfo();
        int documentId = Integer.parseInt(pathInfo.substring("/download/".length()));
        
        Document document = documentDAO.getDocumentById(documentId);
        if (document != null) {
            File file = new File(document.getFilePath());
            if (file.exists()) {
                response.setContentType("application/octet-stream");
                response.setHeader("Content-Disposition", "attachment; filename=\"" + document.getDocumentName() + "\"");
                java.nio.file.Files.copy(file.toPath(), response.getOutputStream());
            }
        }
    }
}
