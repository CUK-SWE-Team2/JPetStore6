/*
 *    Copyright 2010-2026 the original author or authors.
 *
 *    Licensed under the Apache License, Version 2.0 (the "License");
 *    you may not use this file except in compliance with the License.
 *    You may obtain a copy of the License at
 *
 *       https://www.apache.org/licenses/LICENSE-2.0
 *
 *    Unless required by applicable law or agreed to in writing, software
 *    distributed under the License is distributed on an "AS IS" BASIS,
 *    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *    See the License for the specific language governing permissions and
 *    limitations under the License.
 */
package org.mybatis.jpetstore.web.controllers;

import java.util.List;
import java.util.UUID;

import javax.servlet.http.HttpSession;

import org.mybatis.jpetstore.domain.Category;
import org.mybatis.jpetstore.domain.Item;
import org.mybatis.jpetstore.domain.Product;
import org.mybatis.jpetstore.domain.ReviewCriteria;
import org.mybatis.jpetstore.service.CatalogService;
import org.mybatis.jpetstore.service.PetDetailService;
import org.mybatis.jpetstore.service.ReviewService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
@RequestMapping("/catalog")
public class CatalogController {
  private static final String ERROR_VIEW = "common/Error";

  @Autowired
  private CatalogService catalogService;
  @Autowired
  private ReviewService reviewService;

  @Autowired
  private PetDetailService petDetailService;

  @GetMapping({ "", "/" })
  public String viewMain() {
    return "catalog/Main";
  }

  @GetMapping("/viewCategory")
  public String viewCategory(@RequestParam(value = "categoryId", required = false) String categoryId, Model model) {
    if (categoryId != null) {
      List<Product> productList = catalogService.getProductListByCategory(categoryId);
      Category category = catalogService.getCategory(categoryId);
      model.addAttribute("productList", productList);
      model.addAttribute("category", category);
    }
    return "catalog/Category";
  }

  /** HTTP endpoint; the existing two-argument overload below preserves old unit tests. */
  @GetMapping("/viewProduct")
  public String viewProductWithSession(@RequestParam(value = "productId", required = false) String productId,
      HttpSession session, Model model) {
    return prepareProduct(productId, session, model);
  }

  /** Backward-compatible overload for the project's existing CatalogControllerTest. */
  public String viewProduct(String productId, Model model) {
    return prepareProduct(productId, null, model);
  }

  private String prepareProduct(String productId, HttpSession session, Model model) {
    if (productId == null)
      return "catalog/Product";

    Product product = catalogService.getProduct(productId);
    if (product == null) {
      model.addAttribute("message", "존재하지 않는 상품입니다.");
      return ERROR_VIEW;
    }
    addPetDetail(product, model);

    List<Item> itemList = catalogService.getItemListByProduct(productId);
    model.addAttribute("itemList", itemList);
    model.addAttribute("product", product);
    model.addAttribute("commonReviewMetrics", ReviewCriteria.getCommonMetrics());
    model.addAttribute("categoryReviewMetrics", ReviewCriteria.getCategoryMetrics(product.getCategoryId()));

    // reviewService is injected by Spring in production; the legacy Mockito test
    // creates CatalogController with only CatalogService mocked.
    if (reviewService != null) {
      model.addAttribute("reviews", reviewService.getReviewsByProductId(productId));
      model.addAttribute("reviewCount", reviewService.countReviews(productId));
      model.addAttribute("averageRating", reviewService.averageRating(productId));
    }

    Object value = session == null ? null : session.getAttribute("accountBean");
    boolean signedIn = value instanceof AccountController.AccountSession
        && ((AccountController.AccountSession) value).isAuthenticated();
    model.addAttribute("signedIn", signedIn);
    model.addAttribute("canReview", false);

    if (signedIn && reviewService != null) {
      String username = ((AccountController.AccountSession) value).getAccount().getUsername();
      model.addAttribute("canReview", reviewService.hasPurchased(productId, username));
      model.addAttribute("myReview", reviewService.getReviewByProductAndUser(productId, username));
    }

    if (session != null) {
      String csrf = (String) session.getAttribute("reviewCsrfToken");
      if (csrf == null) {
        csrf = UUID.randomUUID().toString();
        session.setAttribute("reviewCsrfToken", csrf);
      }
      model.addAttribute("reviewCsrfToken", csrf);
    }
    return "catalog/Product";
  }

  @GetMapping("/viewItem")
  public String viewItem(@RequestParam("itemId") String itemId, Model model) {
    Item item = catalogService.getItem(itemId);
    if (item == null) {
      model.addAttribute("message", "The requested item was not found.");
      return ERROR_VIEW;
    }
    Product product = item.getProduct();
    model.addAttribute("item", item);
    model.addAttribute("product", product);
    if (product != null) {
      addPetDetail(product, model);
    }
    return "catalog/Item";
  }

  @GetMapping("/viewAllItems")
  public String viewAllItems(Model model) {
    List<Item> itemList = catalogService.getAllItemList();
    model.addAttribute("itemList", itemList);
    return "catalog/AllItems";
  }

  private void addPetDetail(Product product, Model model) {
    petDetailService.getPetDetailByProductId(product.getProductId()).ifPresent(detail -> {
      model.addAttribute("petDetail", detail);
      model.addAttribute("petDetailView", new PetDetailView(detail));
    });
  }

  @GetMapping("/searchProducts")
  public String searchProducts(@RequestParam(value = "keyword", required = false) String keyword, Model model) {
    if (keyword == null || keyword.isEmpty()) {
      model.addAttribute("message", "Please enter a keyword to search for, then press the search button.");
      return ERROR_VIEW;
    }
    List<Product> productList = catalogService.searchProductList(keyword.toLowerCase());
    model.addAttribute("productList", productList);
    return "catalog/SearchProducts";
  }
}