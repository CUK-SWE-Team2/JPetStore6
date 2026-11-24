package org.mybatis.jpetstore.web.controllers;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.Map;

import javax.servlet.http.HttpSession;

import org.mybatis.jpetstore.service.ReviewService;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/review")
public class ReviewController {
    private final ReviewService reviewService;

    public ReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @PostMapping("/save")
    public String save(@RequestParam("productId") String productId,
                       @RequestParam(value = "reviewId", required = false) Long reviewId,
                       @RequestParam("rating") int rating,
                       @RequestParam(value = "content", required = false) String content,
                       @RequestParam("csrfToken") String csrfToken,
                       @RequestParam Map<String, String> form,
                       HttpSession session, RedirectAttributes redirect) {
        String username = currentUsername(session);
        if (username == null) {
            redirect.addFlashAttribute("message", "리뷰 작성은 로그인 후 이용할 수 있습니다.");
            return "redirect:/account";
        }
        if (!validCsrf(session, csrfToken)) {
            redirect.addFlashAttribute("message", "잘못된 요청입니다. 페이지를 새로고침해 주세요.");
            return productRedirect(productId);
        }
        try {
            reviewService.saveReview(productId, reviewId, username, rating, content, form);
            redirect.addFlashAttribute("message", "리뷰가 저장되었습니다.");
        } catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
            redirect.addFlashAttribute("message", e.getMessage());
        }
        return productRedirect(productId);
    }

    @PostMapping("/delete")
    public String delete(@RequestParam("productId") String productId,
                         @RequestParam("reviewId") Long reviewId,
                         @RequestParam("csrfToken") String csrfToken,
                         HttpSession session, RedirectAttributes redirect) {
        String username = currentUsername(session);
        if (username == null) {
            redirect.addFlashAttribute("message", "로그인이 필요합니다.");
            return "redirect:/account";
        }
        if (!validCsrf(session, csrfToken)) {
            redirect.addFlashAttribute("message", "잘못된 요청입니다. 페이지를 새로고침해 주세요.");
            return productRedirect(productId);
        }
        try {
            reviewService.deleteReview(reviewId, productId, username);
            redirect.addFlashAttribute("message", "리뷰가 삭제되었습니다.");
        } catch (IllegalArgumentException | IllegalStateException | SecurityException e) {
            redirect.addFlashAttribute("message", e.getMessage());
        }
        return productRedirect(productId);
    }

    private String currentUsername(HttpSession session) {
        Object value = session.getAttribute("accountBean");
        if (!(value instanceof AccountController.AccountSession)) return null;
        AccountController.AccountSession account = (AccountController.AccountSession) value;
        return account.isAuthenticated() ? account.getAccount().getUsername() : null;
    }

    private boolean validCsrf(HttpSession session, String token) {
        Object expected = session.getAttribute("reviewCsrfToken");
        return expected instanceof String && expected.equals(token);
    }

    private String productRedirect(String productId) {
        return "redirect:/catalog/viewProduct?productId="
                + URLEncoder.encode(productId, StandardCharsets.UTF_8);
    }
}