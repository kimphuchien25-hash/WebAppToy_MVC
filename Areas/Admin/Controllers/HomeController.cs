using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Areas.Admin.Controllers
{
    public class HomeController : Controller
    {
        private GalacticToy_DbContext db = new GalacticToy_DbContext();

        // GET: Admin/Home
        public ActionResult Index()
        {
            ViewBag.CategoryCount = db.Categories.Count();
            ViewBag.ProductCount = db.Products.Count();
            ViewBag.OrderCount = db.Orders.Count();
            ViewBag.TotalRevenue = db.OrderDetails.Any()
                ? db.OrderDetails.Sum(d => (d.Price ?? 0m) * (d.Quantity ?? 0))
                : 0m;

            ViewBag.RecentOrders = db.Orders
                .OrderByDescending(o => o.OrderId)
                .Take(5)
                .ToList();

            var recentProducts = db.Products
                .Include(p => p.Category)
                .OrderByDescending(p => p.ProId)
                .Take(5)
                .ToList();

            return View(recentProducts);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
