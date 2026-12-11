using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Controllers
{
    public class ProductController : Controller
    {
        private GalacticToy_DbContext dbContext = new GalacticToy_DbContext(); //Khai báo 1 lần để sử dụng lại nhiều lần

        // GET: Product
        public ActionResult Index(int? id)
        {
            if (id == null)
            {
                Category category = dbContext.Categories.OrderBy(c => c.Id).FirstOrDefault();
                if (category != null)
                {
                    id = category.Id;
                }
            }
            List<Product> products = id.HasValue
                ? dbContext.Products.Where(p => p.CatId == id.Value).ToList()
                : dbContext.Products.ToList();

            return View(products);
        }

        public ActionResult ProductTwo()
        {
            List<Product> products = dbContext.Products
                .Where(p => p.CatId == 6 || p.CatId == 7)
                .OrderBy(p => p.ProId)
                .ToList();

            return View("Index", products);
        }

        public ActionResult Details(int? id)
        {
            Product product = id.HasValue
                ? dbContext.Products.Find(id.Value)
                : dbContext.Products.OrderBy(p => p.ProId).FirstOrDefault();

            if (product == null)
            {
                return HttpNotFound();
            }

            List<Product> related = dbContext.Products
                .Where(p => p.ProId != product.ProId && p.CatId == product.CatId)
                .OrderBy(p => p.ProId)
                .Take(4)
                .ToList();

            if (related.Count < 4)
            {
                var existingIds = related.Select(r => r.ProId).ToList();
                existingIds.Add(product.ProId);
                var extra = dbContext.Products
                    .Where(p => !existingIds.Contains(p.ProId))
                    .OrderBy(p => p.ProId)
                    .Take(4 - related.Count)
                    .ToList();
                related.AddRange(extra);
            }

            ViewBag.RelatedProducts = related;
            return View(product);
        }

        public ActionResult GetCategory()
        {
            var categories = dbContext.Categories.OrderBy(c => c.Id).ToList();

            return PartialView("_Sidebar", categories);
        }

        public ActionResult GetNewProducts()
        {
            var newProducts = dbContext.Products
                .OrderByDescending(p => p.ProId)
                .Take(3)
                .ToList();

            return PartialView("_NewProducts", newProducts);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                dbContext.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
